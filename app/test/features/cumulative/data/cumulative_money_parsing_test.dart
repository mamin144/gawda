import 'package:flutter_test/flutter_test.dart';
import 'package:gawda_app/features/cumulative/data/repositories/cumulative_repository_impl.dart';

void main() {
  group('cumulativeMoneyFromJson', () {
    test('keeps an exact decimal string as it arrived', () {
      expect(cumulativeMoneyFromJson('1000.00'), '1000.00');
      expect(cumulativeMoneyFromJson('-30.00'), '-30.00');
      expect(cumulativeMoneyFromJson('0'), '0');
    });

    test('accepts a JSON number, which is how PostgREST serializes numeric', () {
      expect(cumulativeMoneyFromJson(1000), '1000.00');
      expect(cumulativeMoneyFromJson(-30.5), '-30.50');
    });

    test('throws on anything else instead of crashing a screen later', () {
      expect(() => cumulativeMoneyFromJson(null), throwsFormatException);
      expect(() => cumulativeMoneyFromJson(true), throwsFormatException);
      expect(() => cumulativeMoneyFromJson(<String, dynamic>{}), throwsFormatException);
    });
  });
}
