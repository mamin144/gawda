import 'package:flutter_test/flutter_test.dart';
import 'package:gawda_app/features/audit/data/models/audit_log_row.dart';

void main() {
  Map<String, dynamic> rowJson({Object? actor = _sentinel, String? entityId = 'e-1'}) {
    final json = <String, dynamic>{
      'id': 42,
      'actor_id': 'a-1',
      'action': 'approve_for_signing',
      'entity': 'certificate',
      'before': {'status': 'in_review'},
      'after': {'status': 'awaiting_signature'},
      'reason': null,
      'created_at': '2026-11-25T09:30:00.000Z',
    };
    if (entityId != null) {
      json['entity_id'] = entityId;
    }
    if (!identical(actor, _sentinel)) {
      json['actor'] = actor;
    }
    return json;
  }

  group('AuditLogRow', () {
    test('maps the profiles embed to the actor name', () {
      final entry = AuditLogRow.fromJson(
        rowJson(actor: {'full_name': 'أحمد'}),
      ).toDomain();
      expect(entry.actorId, 'a-1');
      expect(entry.actorName, 'أحمد');
    });

    test('a null actor embed maps to a null actor name', () {
      final entry = AuditLogRow.fromJson(rowJson(actor: null)).toDomain();
      expect(entry.actorId, 'a-1');
      expect(entry.actorName, isNull);
    });

    test('a missing actor embed maps without throwing', () {
      final entry = AuditLogRow.fromJson(rowJson()).toDomain();
      expect(entry.actorName, isNull);
    });

    test('a missing entity_id maps to a null entity id', () {
      final entry = AuditLogRow.fromJson(rowJson(entityId: null)).toDomain();
      expect(entry.entityId, isNull);
    });

    test('toDomain round-trips every column', () {
      final entry = AuditLogRow.fromJson(rowJson(actor: {'full_name': 'سارة'})).toDomain();
      expect(entry.id, 42);
      expect(entry.action, 'approve_for_signing');
      expect(entry.entity, 'certificate');
      expect(entry.entityId, 'e-1');
      expect(entry.actorId, 'a-1');
      expect(entry.actorName, 'سارة');
      expect(entry.reason, isNull);
      expect(entry.createdAt, DateTime.utc(2026, 11, 25, 9, 30));
      expect(entry.before, {'status': 'in_review'});
      expect(entry.after, {'status': 'awaiting_signature'});
    });
  });
}

/// Distinguishes "argument omitted" from an explicit `null` embed.
const Object _sentinel = Object();
