import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/error/app_failure.dart';
import '../../domain/collection_files.dart';
import '../../domain/entities/collection_bucket.dart';
import '../../domain/entities/site_cumulative_total.dart';
import '../../domain/repositories/cumulative_repository.dart';

/// State of the site user's collections form.
sealed class SiteCollectionState {
  const SiteCollectionState();
}

final class SiteCollectionLoading extends SiteCollectionState {
  const SiteCollectionLoading();
}

/// The form for [siteId], with that site's own [totals].
///
/// [sites] is every site the caller may see (RLS decides, not an argument), so
/// a user mapped to two sites can choose which one a letter belongs to.
/// [actionError] carries the last failed record so the figures stay on screen
/// beside it.
final class SiteCollectionLoaded extends SiteCollectionState {
  const SiteCollectionLoaded({
    required this.siteId,
    required this.buckets,
    required this.totals,
    this.sites = const [],
    this.actionError,
    this.actionInFlight = false,
  });

  final String siteId;
  final List<CollectionBucket> buckets;
  final SiteCumulativeTotal totals;
  final List<SiteCumulativeTotal> sites;
  final AppFailure? actionError;
  final bool actionInFlight;

  @override
  bool operator ==(Object other) =>
      other is SiteCollectionLoaded &&
      other.siteId == siteId &&
      listEquals(other.buckets, buckets) &&
      other.totals == totals &&
      listEquals(other.sites, sites) &&
      other.actionError == actionError &&
      other.actionInFlight == actionInFlight;

  @override
  int get hashCode => Object.hash(
    SiteCollectionLoaded,
    siteId,
    Object.hashAll(buckets),
    totals,
    Object.hashAll(sites),
    actionError,
    actionInFlight,
  );
}

final class SiteCollectionError extends SiteCollectionState {
  const SiteCollectionError(this.failure);

  final AppFailure failure;

  @override
  bool operator ==(Object other) => other is SiteCollectionError && other.failure == failure;

  @override
  int get hashCode => Object.hash(SiteCollectionError, failure);
}

/// Records the letters a site receives from the finance authority.
///
/// The site sees its own totals only, never a list of receipts (owner, Q6).
/// After a letter is recorded the totals are read again: the collected figure
/// is computed in PostgreSQL, never added up here.
class SiteCollectionCubit extends Cubit<SiteCollectionState> {
  SiteCollectionCubit(this._repository, {String Function()? newId})
    : _newId = newId ?? (() => const Uuid().v4()),
      super(const SiteCollectionLoading());

  final CumulativeRepository _repository;
  final String Function() _newId;

  Future<void> load() async {
    emit(const SiteCollectionLoading());
    final totalsResult = await _repository.siteTotals();
    final bucketsResult = await _repository.buckets();
    if (isClosed) return;

    switch ((totalsResult, bucketsResult)) {
      case (Left(value: final failure), _) || (_, Left(value: final failure)):
        emit(SiteCollectionError(failure));
      case (Right(value: final sites), Right(value: final buckets)):
        if (sites.isEmpty) {
          emit(const SiteCollectionError(ForbiddenFailure()));
          return;
        }
        emit(
          SiteCollectionLoaded(
            siteId: sites.first.siteId,
            buckets: buckets,
            totals: sites.first,
            sites: sites,
          ),
        );
    }
  }

  void selectSite(String siteId) {
    final loaded = state;
    if (loaded is! SiteCollectionLoaded) return;
    final totals = loaded.sites.where((s) => s.siteId == siteId).firstOrNull;
    if (totals == null) return;
    emit(
      SiteCollectionLoaded(
        siteId: siteId,
        buckets: loaded.buckets,
        totals: totals,
        sites: loaded.sites,
      ),
    );
  }

  /// Rereads the figures after something outside this form changed them (a
  /// certificate submitted for review moves the inclusive tests total). The
  /// form stays on screen; a failed reread keeps the figures it has.
  Future<void> refreshTotals() async {
    if (state is! SiteCollectionLoaded) return;
    final result = await _repository.siteTotals();
    final loaded = state;
    if (isClosed || loaded is! SiteCollectionLoaded) return;
    final sites = result.toNullable();
    if (sites == null) return;
    final totals = sites.where((s) => s.siteId == loaded.siteId).firstOrNull;
    if (totals == null) return;
    emit(
      SiteCollectionLoaded(
        siteId: loaded.siteId,
        buckets: loaded.buckets,
        totals: totals,
        sites: sites,
        actionError: loaded.actionError,
        actionInFlight: loaded.actionInFlight,
      ),
    );
  }

  /// Records one letter for the open site. Returns true when it was stored.
  Future<bool> record({
    required DateTime collectedOn,
    required String amount,
    String? reference,
    required String? declaredCollectedTotal,
    required List<int> bytes,
    required String fileName,
    required String mime,
    required String sha256Hex,
  }) async {
    final loaded = state;
    if (loaded is! SiteCollectionLoaded || loaded.actionInFlight) return false;
    emit(_copy(loaded, actionInFlight: true));

    final result = await _repository.recordSiteCollection(
      siteId: loaded.siteId,
      collectedOn: collectedOn,
      amount: amount,
      reference: reference,
      declaredCollectedTotal: declaredCollectedTotal,
      storagePath: buildCollectionStoragePath(
        siteId: loaded.siteId,
        collectedOn: collectedOn,
        fileName: fileName,
        newId: _newId,
      ),
      bytes: bytes,
      fileName: fileName,
      mime: mime,
      sha256Hex: sha256Hex,
    );
    if (isClosed) return false;

    switch (result) {
      case Left(value: final failure):
        emit(_copy(loaded, actionError: failure));
        return false;
      case Right():
        final reread = await _repository.siteTotals();
        if (isClosed) return true;
        // The record itself succeeded; a failed re-read keeps the old figures.
        final sites = reread.getOrElse((_) => loaded.sites);
        final totals = sites.where((s) => s.siteId == loaded.siteId).firstOrNull ?? loaded.totals;
        emit(
          SiteCollectionLoaded(
            siteId: loaded.siteId,
            buckets: loaded.buckets,
            totals: totals,
            sites: sites,
          ),
        );
        return true;
    }
  }

  SiteCollectionLoaded _copy(
    SiteCollectionLoaded loaded, {
    AppFailure? actionError,
    bool actionInFlight = false,
  }) => SiteCollectionLoaded(
    siteId: loaded.siteId,
    buckets: loaded.buckets,
    totals: loaded.totals,
    sites: loaded.sites,
    actionError: actionError,
    actionInFlight: actionInFlight,
  );
}
