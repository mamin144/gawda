import '../../certificates/domain/certificate_periods.dart';

/// The due day of a half-month certificate (owner, Q26): the 18th of the
/// month for the first half, the 3rd of the next month for the second.
///
/// The database decides lateness with `public.period_due_date`; this twin
/// only picks which period a screen opens on, so no round trip is needed for
/// that. pgTAP 22 and `period_due_test.dart` pin both to the same four cases.
DateTime periodDueDate(PeriodRef period) => period.half == 1
    ? DateTime(period.year, period.month, 18)
    : DateTime(period.year, period.month + 1, 3);

/// The most recent period whose due day has passed on [now]'s date: the one
/// lateness can already say something about. On the due day itself the period
/// is not yet late.
PeriodRef latestDuePeriod(DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  return recentPeriods(now, count: 4).firstWhere((p) => today.isAfter(periodDueDate(p)));
}
