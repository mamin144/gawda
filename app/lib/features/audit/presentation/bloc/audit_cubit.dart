import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/app_failure.dart';
import '../../domain/entities/audit_entry.dart';
import '../../domain/repositories/audit_repository.dart';

/// Admin view over the append-only audit log, newest first.
sealed class AuditState {
  const AuditState();
}

/// First load (or a retry) in progress.
final class AuditLoading extends AuditState {
  const AuditLoading();

  @override
  bool operator ==(Object other) => other is AuditLoading;

  @override
  int get hashCode => (AuditLoading).hashCode;
}

/// A page of entries plus the entity filter that produced it.
final class AuditLoaded extends AuditState {
  const AuditLoaded({
    required this.entries,
    this.entity,
    this.hasMore = false,
    this.loadingMore = false,
    this.loadMoreError,
  });

  final List<AuditEntry> entries;

  /// The entity filter, or null for every entity.
  final String? entity;

  /// The last page came back full, so another page may exist.
  final bool hasMore;

  /// A [AuditCubit.loadMore] call is in flight.
  final bool loadingMore;

  /// The last [AuditCubit.loadMore] failure. The loaded entries stay on
  /// screen; the list footer shows this and offers a retry.
  final AppFailure? loadMoreError;

  @override
  bool operator ==(Object other) =>
      other is AuditLoaded &&
      listEquals(other.entries, entries) &&
      other.entity == entity &&
      other.hasMore == hasMore &&
      other.loadingMore == loadingMore &&
      other.loadMoreError == loadMoreError;

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(entries), entity, hasMore, loadingMore, loadMoreError);
}

/// The first page (or a filter change) failed.
final class AuditError extends AuditState {
  const AuditError(this.failure);

  final AppFailure failure;

  @override
  bool operator ==(Object other) => other is AuditError && other.failure == failure;

  @override
  int get hashCode => Object.hash(AuditError, failure);
}

class AuditCubit extends Cubit<AuditState> {
  AuditCubit(this._repository, {this.pageSize = 50}) : super(const AuditLoading());

  final AuditRepository _repository;
  final int pageSize;

  List<AuditEntry> _entries = const [];
  String? _entity;
  bool _hasMore = false;

  /// Sequence number of the latest request. A response whose token is no
  /// longer the latest belongs to a superseded filter and is discarded, so a
  /// slow page can never overwrite a newer one.
  int _requestId = 0;

  /// Loads the first page, showing the full-page loading state.
  Future<void> load() async {
    emit(const AuditLoading());
    await _reload();
  }

  /// Appends the next page. Does nothing when the last page was short or a
  /// page is already in flight.
  Future<void> loadMore() async {
    if (!_hasMore || state is! AuditLoaded) {
      return;
    }
    if ((state as AuditLoaded).loadingMore) {
      return;
    }
    final token = ++_requestId;
    _emitLoaded(loadingMore: true);
    final result = await _fetch(offset: _entries.length);
    if (isClosed || token != _requestId) {
      return;
    }
    switch (result) {
      case Left(value: final failure):
        // The entries already on screen are still valid: keep them and let
        // the footer offer a retry instead of replacing the list.
        _emitLoaded(loadMoreError: failure);
      case Right(value: final page):
        final known = _entries.map((entry) => entry.id).toSet();
        _entries = [
          ..._entries,
          ...page.where((entry) => !known.contains(entry.id)),
        ];
        _hasMore = page.length == pageSize;
        _emitLoaded();
    }
  }

  /// Narrows the log to one [entity] (null for all) and re-queries the first
  /// page without dropping back to the full-page loading state.
  Future<void> setEntity(String? entity) async {
    _entity = entity;
    await _reload();
  }

  Future<void> _reload() async {
    final token = ++_requestId;
    final result = await _fetch(offset: 0);
    if (isClosed || token != _requestId) {
      return;
    }
    switch (result) {
      case Left(value: final failure):
        emit(AuditError(failure));
      case Right(value: final page):
        _entries = page;
        _hasMore = page.length == pageSize;
        _emitLoaded();
    }
  }

  Future<Either<AppFailure, List<AuditEntry>>> _fetch({required int offset}) =>
      _repository.list(entity: _entity, limit: pageSize, offset: offset);

  void _emitLoaded({bool loadingMore = false, AppFailure? loadMoreError}) {
    emit(
      AuditLoaded(
        entries: _entries,
        entity: _entity,
        hasMore: _hasMore,
        loadingMore: loadingMore,
        loadMoreError: loadMoreError,
      ),
    );
  }
}
