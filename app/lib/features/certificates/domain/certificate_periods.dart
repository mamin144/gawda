/// Sort orders available to the admin certificate queries.
enum CertificateSort {
  /// Newest certificate date first — the records list.
  newestByDate,

  /// Oldest submission first — the review queue works FIFO.
  oldestBySubmission,
}

/// One half-month period: [half] is 1 for days 1-15 and 2 for day 16 onwards.
class PeriodRef {
  const PeriodRef({required this.year, required this.month, required this.half});

  final int year;
  final int month;
  final int half;

  @override
  bool operator ==(Object other) =>
      other is PeriodRef && other.year == year && other.month == month && other.half == half;

  @override
  int get hashCode => Object.hash(year, month, half);

  @override
  String toString() => 'PeriodRef($year-$month/$half)';
}

/// The [count] most recent half-month periods, newest first, ending with the
/// period that contains [now]. Pure: the caller supplies the clock.
List<PeriodRef> recentPeriods(DateTime now, {int count = 24}) {
  var year = now.year;
  var month = now.month;
  var half = now.day <= 15 ? 1 : 2;

  final periods = <PeriodRef>[];
  for (var i = 0; i < count; i++) {
    periods.add(PeriodRef(year: year, month: month, half: half));
    if (half == 2) {
      half = 1;
    } else {
      half = 2;
      month -= 1;
      if (month == 0) {
        month = 12;
        year -= 1;
      }
    }
  }
  return List.unmodifiable(periods);
}
