import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gawda_app/features/certificates/domain/certificate_periods.dart';
import 'package:gawda_app/features/certificates/presentation/certificate_labels.dart';
import 'package:gawda_app/features/certificates/presentation/widgets/period_picker.dart';
import 'package:gawda_app/l10n/gen/app_localizations.dart';

import '../../../../helpers/localized_app.dart';

void main() {
  final now = DateTime(2026, 11, 29);
  final l10n = lookupAppLocalizations(const Locale('ar'));

  Future<void> pumpPicker(
    WidgetTester tester, {
    required PeriodRef value,
    ValueChanged<PeriodRef>? onChanged,
  }) async {
    await tester.pumpWidget(
      wrapLocalized(
        Scaffold(
          body: PeriodPicker(value: value, onChanged: onChanged ?? (_) {}, now: now),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  // A closed dropdown builds only the selected item, so the offered list is
  // read from the button itself.
  List<PeriodRef?> itemValues(WidgetTester tester) => tester
      .widget<DropdownButton<PeriodRef>>(find.byType(DropdownButton<PeriodRef>))
      .items!
      .map((item) => item.value)
      .toList();

  group('PeriodPicker', () {
    testWidgets('offers one item per recent period, newest first', (tester) async {
      await pumpPicker(tester, value: const PeriodRef(year: 2026, month: 11, half: 2));

      expect(find.byKey(kPeriodPickerKey), findsOneWidget);
      expect(itemValues(tester), recentPeriods(now));
    });

    testWidgets('labels each half of the month by its days', (tester) async {
      await pumpPicker(tester, value: const PeriodRef(year: 2026, month: 11, half: 2));
      expect(find.text('١٦ : آخر الشهر نوفمبر 2026'), findsOneWidget);

      await tester.tap(find.byKey(kPeriodPickerKey));
      await tester.pumpAndSettle();
      expect(find.text('١٦ : آخر الشهر نوفمبر 2026'), findsWidgets);
      expect(find.text('١ : ١٥ نوفمبر 2026'), findsWidgets);
    });

    testWidgets('selecting an item reports that period', (tester) async {
      PeriodRef? picked;
      await pumpPicker(
        tester,
        value: const PeriodRef(year: 2026, month: 11, half: 2),
        onChanged: (period) => picked = period,
      );

      await tester.tap(find.byKey(kPeriodPickerKey));
      await tester.pumpAndSettle();
      await tester.tap(find.text('١ : ١٥ نوفمبر 2026').last);
      await tester.pumpAndSettle();

      expect(picked, const PeriodRef(year: 2026, month: 11, half: 1));
    });

    testWidgets('a stored period older than the list is still offered and selected', (
      tester,
    ) async {
      // Review Focus 3: DropdownButtonFormField asserts when its value matches
      // no item, so an old editable draft must widen the list, not crash it.
      const old = PeriodRef(year: 2024, month: 11, half: 2);
      await pumpPicker(tester, value: old);

      expect(tester.takeException(), isNull);
      expect(itemValues(tester), [old, ...recentPeriods(now)]);
      expect(find.text('١٦ : آخر الشهر نوفمبر 2024'), findsWidgets);
    });
  });

  group('periodPickerLabel', () {
    test('names the month in Arabic for every month', () {
      expect(
        periodPickerLabel(const PeriodRef(year: 2026, month: 1, half: 1), l10n),
        '١ : ١٥ يناير 2026',
      );
      expect(
        periodPickerLabel(const PeriodRef(year: 2025, month: 12, half: 2), l10n),
        '١٦ : آخر الشهر ديسمبر 2025',
      );
    });
  });

  group('canonicalPeriodDate', () {
    test('is day 1 for the first half and day 16 for the second', () {
      expect(
        canonicalPeriodDate(const PeriodRef(year: 2026, month: 2, half: 1)),
        DateTime(2026, 2, 1),
      );
      expect(
        canonicalPeriodDate(const PeriodRef(year: 2026, month: 2, half: 2)),
        DateTime(2026, 2, 16),
      );
    });
  });
}
