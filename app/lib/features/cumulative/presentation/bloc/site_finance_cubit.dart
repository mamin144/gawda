import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/app_failure.dart';
import '../../domain/collection_amount.dart';
import '../../domain/entities/collection_bucket.dart';
import '../../domain/entities/site_collection.dart';
import '../../domain/entities/site_cumulative_total.dart';
import '../../domain/entities/site_opening_balance.dart';
import '../../domain/repositories/cumulative_repository.dart';

/// State of one site's financial history screen.
sealed class SiteFinanceState {
  const SiteFinanceState();
}

final class SiteFinanceInitial extends SiteFinanceState {
  const SiteFinanceInitial();
}

final class SiteFinanceLoading extends SiteFinanceState {
  const SiteFinanceLoading();
}

/// Everything the screen needs for [siteId].
///
/// [totals] and [opening] are null for a site with no history yet — a site
/// that was never in the workbook is a legitimate state, not an error.
/// [actionFailure] carries the last write failure so the figures stay on
/// screen beside it instead of being replaced by an error page.
final class SiteFinanceLoaded extends SiteFinanceState {
  const SiteFinanceLoaded({
    required this.siteId,
    required this.totals,
    required this.opening,
    required this.buckets,
    required this.collections,
    this.actionFailure,
  });

  final String siteId;
  final SiteCumulativeTotal? totals;
  final SiteOpeningBalance? opening;
  final List<CollectionBucket> buckets;
  final List<SiteCollection> collections;
  final AppFailure? actionFailure;

  SiteFinanceLoaded copyWith({
    SiteCumulativeTotal? totals,
    SiteOpeningBalance? opening,
    List<SiteCollection>? collections,
    AppFailure? actionFailure,
  }) => SiteFinanceLoaded(
    siteId: siteId,
    totals: totals ?? this.totals,
    opening: opening ?? this.opening,
    buckets: buckets,
    collections: collections ?? this.collections,
    actionFailure: actionFailure,
  );

  @override
  bool operator ==(Object other) =>
      other is SiteFinanceLoaded &&
      other.siteId == siteId &&
      other.totals == totals &&
      other.opening == opening &&
      listEquals(other.buckets, buckets) &&
      listEquals(other.collections, collections) &&
      other.actionFailure == actionFailure;

  @override
  int get hashCode => Object.hash(
    SiteFinanceLoaded,
    siteId,
    totals,
    opening,
    Object.hashAll(buckets),
    Object.hashAll(collections),
    actionFailure,
  );
}

final class SiteFinanceFailed extends SiteFinanceState {
  const SiteFinanceFailed(this.failure);

  final AppFailure failure;

  @override
  bool operator ==(Object other) => other is SiteFinanceFailed && other.failure == failure;

  @override
  int get hashCode => Object.hash(SiteFinanceFailed, failure);
}

/// Reads and edits one site's opening balance and collection receipts.
///
/// Every write is followed by a fresh read of the site's totals: the three
/// figures the owner signs are computed in PostgreSQL, never recomputed here
/// from the rows on screen.
class SiteFinanceCubit extends Cubit<SiteFinanceState> {
  SiteFinanceCubit(this._repository) : super(const SiteFinanceInitial());

  final CumulativeRepository _repository;
  int _requestId = 0;
  String? _siteId;

  Future<void> load(String siteId) async {
    _siteId = siteId;
    final requestId = ++_requestId;
    emit(const SiteFinanceLoading());

    final totalsFuture = _repository.siteTotals(siteId: siteId);
    final openingFuture = _repository.openingBalance(siteId);
    final bucketsFuture = _repository.buckets();
    final collectionsFuture = _repository.collections(siteId);

    final totalsResult = await totalsFuture;
    final openingResult = await openingFuture;
    final bucketsResult = await bucketsFuture;
    final collectionsResult = await collectionsFuture;
    if (requestId != _requestId || isClosed) return;

    final failure = _firstFailure([
      totalsResult,
      openingResult,
      bucketsResult,
      collectionsResult,
    ]);
    if (failure != null) {
      emit(SiteFinanceFailed(failure));
      return;
    }

    emit(
      SiteFinanceLoaded(
        siteId: siteId,
        totals: _rowFor(siteId, totalsResult.getRight().toNullable()!),
        opening: openingResult.getRight().toNullable(),
        buckets: bucketsResult.getRight().toNullable()!,
        collections: collectionsResult.getRight().toNullable()!,
      ),
    );
  }

  /// Re-reads the site's totals after a write. A read that fails leaves the
  /// figures as they were: the write itself succeeded.
  Future<SiteCumulativeTotal?> _reloadTotals(String siteId) async {
    final result = await _repository.siteTotals(siteId: siteId);
    return result.match((_) => null, (rows) => _rowFor(siteId, rows));
  }

  Future<void> saveOpening(SiteOpeningBalance input) async {
    final loaded = state;
    if (loaded is! SiteFinanceLoaded) return;

    final result = await _repository.saveOpeningBalance(input);
    if (isClosed) return;

    switch (result) {
      case Left(value: final failure):
        emit(loaded.copyWith(actionFailure: failure));
      case Right(value: final saved):
        final totals = await _reloadTotals(loaded.siteId);
        if (isClosed) return;
        emit(
          SiteFinanceLoaded(
            siteId: loaded.siteId,
            totals: totals ?? loaded.totals,
            opening: saved,
            buckets: loaded.buckets,
            collections: loaded.collections,
          ),
        );
    }
  }

  Future<void> addCollection(SiteCollection input) async {
    final loaded = state;
    if (loaded is! SiteFinanceLoaded) return;

    // The same rule as the database's `amount <> 0` check: an empty receipt
    // never leaves the device.
    if (isZeroAmount(input.amount)) {
      emit(loaded.copyWith(actionFailure: const BusinessRuleFailure('amount_zero')));
      return;
    }

    final result = await _repository.addCollection(input);
    if (isClosed) return;

    switch (result) {
      case Left(value: final failure):
        emit(loaded.copyWith(actionFailure: failure));
      case Right(value: final saved):
        final totals = await _reloadTotals(loaded.siteId);
        if (isClosed) return;
        emit(
          SiteFinanceLoaded(
            siteId: loaded.siteId,
            totals: totals ?? loaded.totals,
            opening: loaded.opening,
            buckets: loaded.buckets,
            collections: _inserted(loaded.collections, saved),
          ),
        );
    }
  }

  Future<void> deleteCollection(String id, String? reason) async {
    final loaded = state;
    if (loaded is! SiteFinanceLoaded) return;

    final result = await _repository.deleteCollection(id, reason: reason);
    if (isClosed) return;

    switch (result) {
      case Left(value: final failure):
        emit(loaded.copyWith(actionFailure: failure));
      case Right():
        final totals = await _reloadTotals(loaded.siteId);
        if (isClosed) return;
        emit(
          SiteFinanceLoaded(
            siteId: loaded.siteId,
            totals: totals ?? loaded.totals,
            opening: loaded.opening,
            buckets: loaded.buckets,
            collections: [
              for (final row in loaded.collections)
                if (row.id != id) row,
            ],
          ),
        );
    }
  }

  /// Re-reads everything for the site currently on screen.
  Future<void> retry() => load(_siteId ?? '');

  static AppFailure? _firstFailure(List<Either<AppFailure, Object?>> results) {
    for (final result in results) {
      final failure = result.getLeft().toNullable();
      if (failure != null) return failure;
    }
    return null;
  }

  /// The site's row, or null when the site has no cumulative figures yet.
  static SiteCumulativeTotal? _rowFor(String siteId, List<SiteCumulativeTotal> rows) {
    for (final row in rows) {
      if (row.siteId == siteId) return row;
    }
    return null;
  }

  /// [saved] placed in the order the database reads receipts back in
  /// (newest `collected_on` first), so the list on screen matches the next
  /// read instead of showing the new row at the bottom until a reload.
  static List<SiteCollection> _inserted(List<SiteCollection> rows, SiteCollection saved) {
    final out = [...rows];
    final at = out.indexWhere((row) => row.collectedOn.isBefore(saved.collectedOn));
    out.insert(at == -1 ? out.length : at, saved);
    return out;
  }
}
