import 'package:flutter_test/flutter_test.dart';
import 'package:gawda_app/features/cumulative/domain/money_minor_units.dart';

void main() {
  group('amountToSignedMinorUnits', () {
    test('converts a whole amount', () {
      expect(amountToSignedMinorUnits('1200'), 120000);
    });

    test('converts two decimal places', () {
      expect(amountToSignedMinorUnits('33539.37'), 3353937);
    });

    test('pads a single decimal place', () {
      expect(amountToSignedMinorUnits('10.5'), 1050);
    });

    test('keeps the sign of an overpaid remainder', () {
      expect(amountToSignedMinorUnits('-33539.37'), -3353937);
    });

    test('a negative amount below one unit stays negative', () {
      expect(amountToSignedMinorUnits('-0.01'), -1);
    });

    test('zero is zero either way', () {
      expect(amountToSignedMinorUnits('0'), 0);
      expect(amountToSignedMinorUnits('-0.00'), 0);
    });

    test('throws on anything that is not a plain decimal', () {
      // A chart must not silently plot a figure it failed to read.
      expect(() => amountToSignedMinorUnits(''), throwsFormatException);
      expect(() => amountToSignedMinorUnits('1,200.00'), throwsFormatException);
      expect(() => amountToSignedMinorUnits('12.345'), throwsFormatException);
      expect(() => amountToSignedMinorUnits('abc'), throwsFormatException);
    });
  });

  group('collectionPercent', () {
    test('is the collected share of the tested total, rounded', () {
      expect(collectionPercent(collectedMinor: 5000, testsMinor: 10000), 50);
      expect(collectionPercent(collectedMinor: 3333, testsMinor: 10000), 33);
      expect(collectionPercent(collectedMinor: 6666, testsMinor: 10000), 67);
    });

    test('is null when nothing was tested, so the ring shows no share', () {
      expect(collectionPercent(collectedMinor: 0, testsMinor: 0), isNull);
      expect(collectionPercent(collectedMinor: 500, testsMinor: 0), isNull);
    });

    test('is not clamped, so an overpaid site reads above a hundred', () {
      expect(collectionPercent(collectedMinor: 12000, testsMinor: 10000), 120);
    });

    test('a negative tested total cannot produce a share', () {
      expect(collectionPercent(collectedMinor: 100, testsMinor: -100), isNull);
    });
  });

  group('minorUnitsToAmount', () {
    test('turns piastres back into exact decimal text', () {
      expect(minorUnitsToAmount(2500), '25.00');
      expect(minorUnitsToAmount(5), '0.05');
      expect(minorUnitsToAmount(0), '0.00');
      expect(minorUnitsToAmount(123456789), '1234567.89');
    });

    test('keeps the sign of a negative amount', () {
      expect(minorUnitsToAmount(-2500), '-25.00');
      expect(minorUnitsToAmount(-5), '-0.05');
    });

    test('round-trips through amountToSignedMinorUnits', () {
      for (final minor in [0, 1, -1, 99, -100, 2500, -987654]) {
        expect(amountToSignedMinorUnits(minorUnitsToAmount(minor)), minor);
      }
    });
  });
}
