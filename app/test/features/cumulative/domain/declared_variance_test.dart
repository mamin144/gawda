import 'package:flutter_test/flutter_test.dart';
import 'package:gawda_app/features/cumulative/domain/declared_variance.dart';

void main() {
  group('declaredVariance', () {
    test('no declared figure when the site typed nothing', () {
      expect(declaredVariance(declared: null, computed: '1000.00'), isA<NoDeclaredFigure>());
      expect(declaredVariance(declared: '', computed: '1000.00'), isA<NoDeclaredFigure>());
      expect(declaredVariance(declared: '   ', computed: '1000.00'), isA<NoDeclaredFigure>());
    });

    test('the same amount written differently matches', () {
      // Review Focus 2: otherwise every site sees a permanent warning.
      expect(declaredVariance(declared: '1000', computed: '1000.00'), isA<Matches>());
      expect(declaredVariance(declared: '0', computed: '0.00'), isA<Matches>());
      expect(declaredVariance(declared: '10.5', computed: '10.50'), isA<Matches>());
    });

    test('a higher declared figure differs by a positive amount', () {
      final variance = declaredVariance(declared: '1025.00', computed: '1000.00');
      expect(variance, isA<Differs>());
      expect((variance as Differs).signedMinorUnits, 2500);
    });

    test('a lower declared figure differs by a negative amount', () {
      final variance = declaredVariance(declared: '975.00', computed: '1000.00');
      expect(variance, isA<Differs>());
      expect((variance as Differs).signedMinorUnits, -2500);
    });

    test('a signed computed figure is compared exactly', () {
      final variance = declaredVariance(declared: '0.01', computed: '-0.01');
      expect((variance as Differs).signedMinorUnits, 2);
    });

    test('a declared figure that is not a plain decimal is unreadable', () {
      // Review Focus 1: a FormatException must not escape.
      expect(declaredVariance(declared: '1,000.00', computed: '1000.00'), isA<Unreadable>());
      expect(declaredVariance(declared: '١٢٣٤', computed: '1234.00'), isA<Unreadable>());
      expect(declaredVariance(declared: 'abc', computed: '1000.00'), isA<Unreadable>());
      expect(declaredVariance(declared: '10.005', computed: '10.00'), isA<Unreadable>());
    });

    test('an unparsable computed figure is unreadable', () {
      expect(declaredVariance(declared: '1000.00', computed: ''), isA<Unreadable>());
      expect(declaredVariance(declared: '1000.00', computed: 'n/a'), isA<Unreadable>());
    });

    test('equal variances compare equal', () {
      expect(const Differs(2500), const Differs(2500));
      expect(const Differs(2500).hashCode, const Differs(2500).hashCode);
      expect(const Differs(2500) == const Differs(-2500), isFalse);
    });
  });
}
