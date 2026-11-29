import 'package:flutter_test/flutter_test.dart';
import 'package:gawda_app/features/certificates/domain/certificate_periods.dart';
import 'package:gawda_app/features/dashboard/domain/period_due.dart';

void main() {
  group('periodDueDate', () {
    // The same four cases pgTAP 22 pins for public.period_due_date.
    test('mirrors the database rule (Q26)', () {
      expect(
        periodDueDate(const PeriodRef(year: 2026, month: 11, half: 1)),
        DateTime(2026, 11, 18),
      );
      expect(periodDueDate(const PeriodRef(year: 2026, month: 11, half: 2)), DateTime(2026, 12, 3));
      expect(periodDueDate(const PeriodRef(year: 2026, month: 12, half: 2)), DateTime(2027, 1, 3));
      expect(periodDueDate(const PeriodRef(year: 2026, month: 2, half: 2)), DateTime(2026, 3, 3));
    });
  });

  group('latestDuePeriod', () {
    test('after the 18th, the first half of this month has fallen due', () {
      expect(
        latestDuePeriod(DateTime(2026, 11, 20)),
        const PeriodRef(year: 2026, month: 11, half: 1),
      );
    });

    test('before the 18th, it is the second half of last month', () {
      expect(
        latestDuePeriod(DateTime(2026, 11, 10)),
        const PeriodRef(year: 2026, month: 10, half: 2),
      );
    });

    test('on the due day itself the period is not yet late', () {
      expect(
        latestDuePeriod(DateTime(2026, 11, 18)),
        const PeriodRef(year: 2026, month: 10, half: 2),
      );
      expect(
        latestDuePeriod(DateTime(2026, 11, 3)),
        const PeriodRef(year: 2026, month: 10, half: 1),
      );
    });

    test('early January reaches back into December', () {
      expect(
        latestDuePeriod(DateTime(2027, 1, 2)),
        const PeriodRef(year: 2026, month: 12, half: 1),
      );
    });
  });
}
