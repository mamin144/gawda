import '../../../../core/error/result.dart';
import '../../../certificates/domain/certificate_periods.dart';
import '../entities/dashboard_totals.dart';

/// The half-month period aggregates. Every read is scoped by RLS: an admin
/// sees every site, a site user only their own, with no site argument needed.
abstract interface class DashboardRepository {
  /// How many certificates sit in each status for [period]; a status with
  /// none is absent, not zero.
  Future<Result<List<StatusCount>>> statusCounts(PeriodRef period, {String? siteId});

  /// Per active site, in name order: how many certificates and their summed
  /// amount for [period].
  Future<Result<List<SitePeriodTotal>>> sitePeriodTotals(PeriodRef period, {String? siteId});

  /// Sites late for [period] by its due day (Q26), in name order.
  Future<Result<List<PeriodLateness>>> periodLateness(PeriodRef period);
}
