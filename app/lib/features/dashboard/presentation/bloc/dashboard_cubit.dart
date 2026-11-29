import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/app_failure.dart';
import '../../../certificates/domain/certificate_periods.dart';
import '../../../certificates/domain/entities/certificate.dart';
import '../../../certificates/domain/entities/certificate_status.dart';
import '../../../certificates/domain/repositories/certificates_repository.dart';
import '../../../sites/domain/entities/site.dart';
import '../../../sites/domain/repositories/sites_repository.dart';
import '../../domain/entities/dashboard_totals.dart';
import '../../domain/period_due.dart';
import '../../domain/repositories/dashboard_repository.dart';

sealed class DashboardState {
  const DashboardState();
}

final class DashboardLoading extends DashboardState {
  const DashboardLoading();

  @override
  bool operator ==(Object other) => other is DashboardLoading;

  @override
  int get hashCode => (DashboardLoading).hashCode;
}

final class DashboardError extends DashboardState {
  const DashboardError(this.failure);

  final AppFailure failure;

  @override
  bool operator ==(Object other) => other is DashboardError && other.failure == failure;

  @override
  int get hashCode => Object.hash(DashboardError, failure);
}

/// One half-month period for the owner: how many certificates sit in each
/// status, what each site entered, and what needs attention - sites late by
/// their due day, certificates in review, certificates returned.
final class DashboardLoaded extends DashboardState {
  const DashboardLoaded({
    required this.sites,
    required this.period,
    required this.siteId,
    required this.statusCounts,
    required this.totals,
    required this.late,
    required this.inReview,
    required this.returned,
  });

  final List<Site> sites;
  final PeriodRef period;
  final String? siteId;
  final List<StatusCount> statusCounts;
  final List<SitePeriodTotal> totals;
  final List<PeriodLateness> late;
  final List<Certificate> inReview;
  final List<Certificate> returned;

  @override
  bool operator ==(Object other) =>
      other is DashboardLoaded &&
      listEquals(other.sites, sites) &&
      other.period == period &&
      other.siteId == siteId &&
      listEquals(other.statusCounts, statusCounts) &&
      listEquals(other.totals, totals) &&
      listEquals(other.late, late) &&
      listEquals(other.inReview, inReview) &&
      listEquals(other.returned, returned);

  @override
  int get hashCode => Object.hash(
    period,
    siteId,
    Object.hashAll(sites),
    Object.hashAll(statusCounts),
    Object.hashAll(totals),
    Object.hashAll(late),
    Object.hashAll(inReview),
    Object.hashAll(returned),
  );
}

/// Reads one period's aggregates. Every figure is the database's; nothing is
/// summed here. Lateness is never filtered by site: it is the owner's
/// overview of who is late, and a site filter narrows the other lists only.
class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(this._dashboard, this._sites, this._certs, {required this.now})
    : super(const DashboardLoading());

  final DashboardRepository _dashboard;
  final SitesRepository _sites;
  final CertificatesRepository _certs;

  /// The clock, injected so the default period is deterministic in tests.
  final DateTime Function() now;

  int _requestId = 0;
  PeriodRef? _period;
  String? _siteId;

  Future<void> load() {
    _period ??= latestDuePeriod(now());
    return _read();
  }

  Future<void> setPeriod(PeriodRef period) {
    _period = period;
    return _read();
  }

  Future<void> setSite(String? siteId) {
    _siteId = siteId;
    return _read();
  }

  Future<void> _read() async {
    final requestId = ++_requestId;
    final period = _period ?? latestDuePeriod(now());
    final siteId = _siteId;
    if (state is! DashboardLoaded) emit(const DashboardLoading());

    final siteIds = siteId == null ? null : [siteId];
    Future<dynamic> list(CertificateStatus status) => _certs.listAll(
      siteIds: siteIds,
      year: period.year,
      month: period.month,
      half: period.half,
      status: status,
    );

    final results = await Future.wait<dynamic>([
      _sites.list(),
      _dashboard.statusCounts(period, siteId: siteId),
      _dashboard.sitePeriodTotals(period, siteId: siteId),
      _dashboard.periodLateness(period),
      list(CertificateStatus.inReview),
      list(CertificateStatus.returned),
    ]);
    if (isClosed || requestId != _requestId) return;

    final failure = results
        .whereType<Either<AppFailure, Object?>>()
        .map((r) => r.getLeft().toNullable())
        .nonNulls
        .firstOrNull;
    if (failure != null) {
      emit(DashboardError(failure));
      return;
    }

    T right<T>(Object? result) => (result as Either<AppFailure, T>).getRight().toNullable() as T;
    emit(
      DashboardLoaded(
        sites: right<List<Site>>(results[0]),
        period: period,
        siteId: siteId,
        statusCounts: right<List<StatusCount>>(results[1]),
        totals: right<List<SitePeriodTotal>>(results[2]),
        late: right<List<PeriodLateness>>(results[3]),
        inReview: right<List<Certificate>>(results[4]),
        returned: right<List<Certificate>>(results[5]),
      ),
    );
  }
}
