import 'package:flutter_test/flutter_test.dart';
import 'package:gawda_app/features/audit/domain/audit_diff.dart';

void main() {
  group('changedFields', () {
    test('returns empty when both snapshots are null', () {
      expect(changedFields(null, null), isEmpty);
    });

    test('returns empty when the snapshots are equal', () {
      final before = {'status': 'in_review', 'amount': '100'};
      final after = {'status': 'in_review', 'amount': '100'};
      expect(changedFields(before, after), isEmpty);
    });

    test('reports a changed value as strings on both sides', () {
      final changes = changedFields(
        {'status': 'in_review'},
        {'status': 'approved'},
      );
      expect(changes, hasLength(1));
      expect(changes.single.field, 'status');
      expect(changes.single.before, 'in_review');
      expect(changes.single.after, 'approved');
    });

    test('a key only in after has a null before', () {
      final changes = changedFields({'a': 1}, {'a': 1, 'b': 'new'});
      expect(changes, hasLength(1));
      expect(changes.single.field, 'b');
      expect(changes.single.before, isNull);
      expect(changes.single.after, 'new');
    });

    test('a key only in before has a null after', () {
      final changes = changedFields({'gone': true}, const {});
      expect(changes, hasLength(1));
      expect(changes.single.field, 'gone');
      expect(changes.single.before, 'true');
      expect(changes.single.after, isNull);
    });

    test('nested values are stringified, not traversed', () {
      final changes = changedFields(
        {
          'meta': {'a': 1},
        },
        {
          'meta': {'a': 2},
        },
      );
      expect(changes, hasLength(1));
      expect(changes.single.field, 'meta');
      expect(changes.single.before, '{"a":1}');
      expect(changes.single.after, '{"a":2}');
    });

    test('numbers and booleans become plain strings, lists stay JSON', () {
      final changes = changedFields(
        {
          'count': 1,
          'active': false,
          'tags': ['a'],
        },
        {
          'count': 2,
          'active': true,
          'tags': ['a', 'b'],
        },
      );
      expect(changes.map((change) => change.field), ['active', 'count', 'tags']);
      expect(changes.first.before, 'false');
      expect(changes.first.after, 'true');
      expect(changes[1].before, '1');
      expect(changes[1].after, '2');
      expect(changes.last.before, '["a"]');
      expect(changes.last.after, '["a","b"]');
    });

    test('sorts the result by field name', () {
      final changes = changedFields(
        {'zeta': 1, 'alpha': 1, 'middle': 1},
        {'zeta': 2, 'alpha': 2, 'middle': 2},
      );
      expect(changes.map((change) => change.field), ['alpha', 'middle', 'zeta']);
    });
  });
}
