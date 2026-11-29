import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../certificates/domain/certificate_periods.dart';
import '../../domain/entities/dashboard_totals.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../services/dashboard_service.dart';

Future<Result<T>> _guard<T>(Future<T> Function() body) async {
  try {
    return Right(await body());
  } catch (error) {
    return Left(mapExceptionToFailure(error));
  }
}

/// The period aggregates over [DashboardService]. Nothing is summed here:
/// every figure is the database's own.
class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl(this._service);

  final DashboardService _service;

  @override
  Future<Result<List<StatusCount>>> statusCounts(PeriodRef period, {String? siteId}) =>
      _guard(() async {
        final rows = await _service.fetchStatusCounts(
          year: period.year,
          month: period.month,
          half: period.half,
          siteId: siteId,
        );
        return rows.map(StatusCount.fromJson).toList();
      });

  @override
  Future<Result<List<SitePeriodTotal>>> sitePeriodTotals(PeriodRef period, {String? siteId}) =>
      _guard(() async {
        final rows = await _service.fetchSitePeriodTotals(
          year: period.year,
          month: period.month,
          half: period.half,
          siteId: siteId,
        );
        return rows.map(SitePeriodTotal.fromJson).toList();
      });

  @override
  Future<Result<List<PeriodLateness>>> periodLateness(PeriodRef period) => _guard(() async {
    final rows = await _service.fetchPeriodLateness(
      year: period.year,
      month: period.month,
      half: period.half,
    );
    return rows.map(PeriodLateness.fromJson).toList();
  });
}
