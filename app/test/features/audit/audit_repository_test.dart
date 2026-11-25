import 'package:flutter_test/flutter_test.dart';
import 'package:gawda_app/core/error/app_failure.dart';
import 'package:gawda_app/features/audit/data/repositories/audit_repository_impl.dart';
import 'package:gawda_app/features/audit/data/services/audit_service.dart';
import 'package:gawda_app/features/audit/domain/entities/audit_entry.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockAuditService extends Mock implements AuditService {}

void main() {
  late MockAuditService service;
  late AuditRepositoryImpl repository;

  final row = <String, dynamic>{
    'id': 7,
    'actor_id': 'a-1',
    'action': 'return_certificate',
    'entity': 'certificate',
    'entity_id': 'c-1',
    'before': {'status': 'in_review'},
    'after': {'status': 'returned'},
    'reason': 'ناقص',
    'created_at': '2026-11-25T10:00:00.000Z',
    'actor': {'full_name': 'أحمد'},
  };

  setUp(() {
    service = MockAuditService();
    repository = AuditRepositoryImpl(service);
  });

  test('passes the filter and range to the service and maps the rows', () async {
    when(
      () => service.fetchLogs(
        entity: 'certificate',
        entityId: null,
        limit: 25,
        offset: 50,
      ),
    ).thenAnswer((_) async => [row]);

    final result = await repository.list(
      entity: 'certificate',
      limit: 25,
      offset: 50,
    );

    expect(result.isRight(), isTrue);
    final entries = result.getOrElse((_) => const <AuditEntry>[]);
    expect(entries, hasLength(1));
    expect(entries.single.id, 7);
    expect(entries.single.actorName, 'أحمد');
    expect(entries.single.reason, 'ناقص');
    verify(
      () => service.fetchLogs(
        entity: 'certificate',
        entityId: null,
        limit: 25,
        offset: 50,
      ),
    ).called(1);
  });

  test('forwards the entity id filter', () async {
    when(
      () => service.fetchLogs(
        entity: 'certificate',
        entityId: 'c-1',
        limit: 50,
        offset: 0,
      ),
    ).thenAnswer((_) async => const []);

    final result = await repository.list(entity: 'certificate', entityId: 'c-1');

    expect(result.isRight(), isTrue);
    verify(
      () => service.fetchLogs(
        entity: 'certificate',
        entityId: 'c-1',
        limit: 50,
        offset: 0,
      ),
    ).called(1);
  });

  test('maps a permission error to ForbiddenFailure', () async {
    when(
      () => service.fetchLogs(
        entity: null,
        entityId: null,
        limit: 50,
        offset: 0,
      ),
    ).thenThrow(PostgrestException(message: 'denied', code: '42501'));

    final result = await repository.list();

    expect(result.isLeft(), isTrue);
    result.match(
      (failure) => expect(failure, isA<ForbiddenFailure>()),
      (_) => fail('expected a failure'),
    );
  });
}
