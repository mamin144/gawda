import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/app_failure.dart';
import '../../../sites/domain/entities/site.dart';
import '../../../sites/domain/repositories/sites_repository.dart';
import '../../domain/certificate_periods.dart';
import '../../domain/entities/certificate.dart';
import '../../domain/entities/certificate_status.dart';
import '../../domain/repositories/certificates_repository.dart';

/// Admin view over certificates of every site the caller may read.
///
/// Filtering, sorting and paging happen server-side ([CertificatesRepository.listAll]);
/// only the free-text search is resolved here, against the site list, because
/// the server filter takes site ids.
sealed class AdminCertificatesState {
  const AdminCertificatesState();
}

/// First load in progress (no records yet).
final class AdminCertificatesLoading extends AdminCertificatesState {
  const AdminCertificatesLoading();

  @override
  bool operator ==(Object other) => other is AdminCertificatesLoading;

  @override
  int get hashCode => (AdminCertificatesLoading).hashCode;
}

/// A page of records plus the filters that produced it and the site list the
/// filter bar and the search are built from.
final class AdminCertificatesLoaded extends AdminCertificatesState {
  const AdminCertificatesLoaded({
    required this.sites,
    required this.records,
    this.siteId,
    this.period,
    this.status,
    this.query = '',
    this.hasMore = false,
    this.loadingMore = false,
    this.loadMoreError,
  });

  final List<Site> sites;
  final List<Certificate> records;
  final String? siteId;
  final PeriodRef? period;
  final CertificateStatus? status;
  final String query;

  /// The last page came back full, so another page may exist.
  final bool hasMore;

  /// A [AdminCertificatesCubit.loadMore] call is in flight.
  final bool loadingMore;

  /// The last [AdminCertificatesCubit.loadMore] failure. The loaded page stays
  /// on screen; the list footer shows this and offers a retry.
  final AppFailure? loadMoreError;

  @override
  bool operator ==(Object other) =>
      other is AdminCertificatesLoaded &&
      listEquals(other.sites, sites) &&
      listEquals(other.records, records) &&
      other.siteId == siteId &&
      other.period == period &&
      other.status == status &&
      other.query == query &&
      other.hasMore == hasMore &&
      other.loadingMore == loadingMore &&
      other.loadMoreError == loadMoreError;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(sites),
    Object.hashAll(records),
    siteId,
    period,
    status,
    query,
    hasMore,
    loadingMore,
    loadMoreError,
  );
}

/// The first page (or a filter change) failed.
final class AdminCertificatesError extends AdminCertificatesState {
  const AdminCertificatesError(this.failure);

  final AppFailure failure;

  @override
  bool operator ==(Object other) => other is AdminCertificatesError && other.failure == failure;

  @override
  int get hashCode => Object.hash(AdminCertificatesError, failure);
}

class AdminCertificatesCubit extends Cubit<AdminCertificatesState> {
  AdminCertificatesCubit(
    this._certs,
    this._sites, {
    this.sort = CertificateSort.newestByDate,
    this.fixedStatus,
    this.pageSize = 100,
  }) : super(const AdminCertificatesLoading());

  /// How long typing settles before the search re-queries.
  static const queryDebounce = Duration(milliseconds: 300);

  final CertificatesRepository _certs;
  final SitesRepository _sites;

  /// Server-side ordering of the list.
  final CertificateSort sort;

  /// A status the screen pins (the review queue pins `inReview`); when set, the
  /// status filter is not the user's to change.
  final CertificateStatus? fixedStatus;
  final int pageSize;

  List<Site> _allSites = const [];
  List<Certificate> _records = const [];
  String? _siteId;
  PeriodRef? _period;
  CertificateStatus? _status;
  String _query = '';
  bool _hasMore = false;
  Timer? _debounce;

  /// Sequence number of the latest request. A response whose token is no
  /// longer the latest belongs to a superseded filter and is discarded, so a
  /// slow page can never overwrite a newer one.
  int _requestId = 0;

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }

  Future<void> load() async {
    emit(const AdminCertificatesLoading());
    final token = ++_requestId;
    final sitesResult = await _sites.list();
    if (isClosed || token != _requestId) {
      return;
    }
    if (sitesResult case Left(value: final failure)) {
      emit(AdminCertificatesError(failure));
      return;
    }
    _allSites = sitesResult.getOrElse((_) => const <Site>[]);
    await _reload();
  }

  /// Appends the next page. Does nothing when the last page was short or a
  /// page is already in flight.
  Future<void> loadMore() async {
    if (!_hasMore || state is! AdminCertificatesLoaded) {
      return;
    }
    if ((state as AdminCertificatesLoaded).loadingMore) {
      return;
    }
    final token = ++_requestId;
    _emitLoaded(loadingMore: true);
    final result = await _fetch(offset: _records.length);
    if (isClosed || token != _requestId) {
      return;
    }
    switch (result) {
      case Left(value: final failure):
        // The page already on screen is still valid: keep it and let the
        // footer offer a retry instead of replacing the list with an error.
        _emitLoaded(loadMoreError: failure);
      case Right(value: final page):
        final known = _records.map((record) => record.id).toSet();
        _records = [
          ..._records,
          ...page.where((record) => !known.contains(record.id)),
        ];
        _hasMore = page.length == pageSize;
        _emitLoaded();
    }
  }

  Future<void> setSite(String? siteId) async {
    _siteId = siteId;
    await _reload();
  }

  Future<void> setPeriod(PeriodRef? period) async {
    _period = period;
    await _reload();
  }

  Future<void> setStatus(CertificateStatus? status) async {
    _status = status;
    await _reload();
  }

  /// Free-text search over site code and name, debounced by [queryDebounce].
  void setQuery(String query) {
    _query = query;
    _debounce?.cancel();
    _debounce = Timer(queryDebounce, () {
      if (!isClosed) {
        _reload();
      }
    });
  }

  /// Drops every filter (search, site, period, status) and re-queries once, so
  /// clearing the bar costs a single request instead of one per filter.
  Future<void> clearFilters() async {
    _query = '';
    _siteId = null;
    _period = null;
    _status = null;
    _debounce?.cancel();
    await _reload();
  }

  /// Re-queries the first page with the current filters and emits the result.
  Future<void> _reload() async {
    final token = ++_requestId;
    final siteIds = _resolveSiteIds();
    if (siteIds != null && siteIds.isEmpty) {
      // The search matches no site the caller can see: nothing to ask for.
      _records = const [];
      _hasMore = false;
      _emitLoaded();
      return;
    }
    final result = await _fetch(offset: 0, siteIds: siteIds);
    if (isClosed || token != _requestId) {
      return;
    }
    switch (result) {
      case Left(value: final failure):
        emit(AdminCertificatesError(failure));
      case Right(value: final page):
        _records = page;
        _hasMore = page.length == pageSize;
        _emitLoaded();
    }
  }

  Future<Either<AppFailure, List<Certificate>>> _fetch({
    required int offset,
    List<String>? siteIds,
  }) => _certs.listAll(
    siteIds: siteIds ?? _resolveSiteIds(),
    year: _period?.year,
    month: _period?.month,
    half: _period?.half,
    status: fixedStatus ?? _status,
    sort: sort,
    limit: pageSize,
    offset: offset,
  );

  /// The site ids the server filter should use: null for no site filter, or
  /// the ids the search (narrowed by the site filter) resolves to.
  List<String>? _resolveSiteIds() {
    final needle = _query.trim().toLowerCase();
    if (needle.isEmpty) {
      return _siteId == null ? null : [_siteId!];
    }
    var matches = _allSites.where(
      (site) =>
          site.code.toLowerCase().contains(needle) || site.name.toLowerCase().contains(needle),
    );
    if (_siteId != null) {
      matches = matches.where((site) => site.id == _siteId);
    }
    return matches.map((site) => site.id).toList(growable: false);
  }

  void _emitLoaded({bool loadingMore = false, AppFailure? loadMoreError}) {
    emit(
      AdminCertificatesLoaded(
        sites: _allSites,
        records: _records,
        siteId: _siteId,
        period: _period,
        status: _status,
        query: _query,
        hasMore: _hasMore,
        loadingMore: loadingMore,
        loadMoreError: loadMoreError,
      ),
    );
  }
}
