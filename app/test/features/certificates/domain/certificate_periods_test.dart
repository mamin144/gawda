import 'package:flutter_test/flutter_test.dart';
import 'package:gawda_app/features/certificates/domain/certificate_periods.dart';

void main() {
  test('recentPeriods starts at the half containing the given day', () {
    final periods = recentPeriods(DateTime(2026, 11, 20));

    expect(periods.first, const PeriodRef(year: 2026, month: 11, half: 2));
    expect(periods[1], const PeriodRef(year: 2026, month: 11, half: 1));
    expect(periods[2], const PeriodRef(year: 2026, month: 10, half: 2));
    expect(periods[3], const PeriodRef(year: 2026, month: 10, half: 1));
  });

  test('a day in the first half of the month starts at half 1', () {
    expect(
      recentPeriods(DateTime(2026, 11, 15)).first,
      const PeriodRef(year: 2026, month: 11, half: 1),
    );
    expect(
      recentPeriods(DateTime(2026, 11, 16)).first,
      const PeriodRef(year: 2026, month: 11, half: 2),
    );
  });

  test('count defaults to 24 and the oldest entry is twelve months back', () {
    final periods = recentPeriods(DateTime(2026, 11, 20));

    expect(periods, hasLength(24));
    expect(periods.last, const PeriodRef(year: 2025, month: 12, half: 1));
  });

  test('count is honoured', () {
    expect(recentPeriods(DateTime(2026, 11, 20), count: 3), [
      const PeriodRef(year: 2026, month: 11, half: 2),
      const PeriodRef(year: 2026, month: 11, half: 1),
      const PeriodRef(year: 2026, month: 10, half: 2),
    ]);
  });

  test('the January boundary rolls back into the previous year', () {
    final periods = recentPeriods(DateTime(2026, 1, 3), count: 3);

    expect(periods[0], const PeriodRef(year: 2026, month: 1, half: 1));
    expect(periods[1], const PeriodRef(year: 2025, month: 12, half: 2));
    expect(periods[2], const PeriodRef(year: 2025, month: 12, half: 1));
  });

  test('PeriodRef has value equality', () {
    expect(
      const PeriodRef(year: 2026, month: 11, half: 2),
      const PeriodRef(year: 2026, month: 11, half: 2),
    );
    expect(
      const PeriodRef(year: 2026, month: 11, half: 2),
      isNot(const PeriodRef(year: 2026, month: 11, half: 1)),
    );
  });
}
