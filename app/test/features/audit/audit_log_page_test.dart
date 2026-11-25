import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gawda_app/features/audit/domain/entities/audit_entry.dart';
import 'package:gawda_app/features/audit/domain/repositories/audit_repository.dart';
import 'package:gawda_app/features/audit/presentation/pages/audit_log_page.dart';
import 'package:gawda_app/l10n/gen/app_localizations_ar.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/localized_app.dart';

class MockAuditRepository extends Mock implements AuditRepository {}

void main() {
  late MockAuditRepository repo;
  final l10n = AppLocalizationsAr();

  AuditEntry entry({
    int id = 1,
    String action = 'approve_for_signing',
    String entity = 'certificate',
    String? actorName = 'أحمد',
    String? reason,
    Map<String, dynamic>? before,
    Map<String, dynamic>? after,
  }) => AuditEntry(
    id: id,
    action: action,
    entity: entity,
    entityId: 'e-1',
    actorId: 'a-1',
    actorName: actorName,
    reason: reason,
    createdAt: DateTime(2026, 11, 25, 9, 30),
    before: before ?? {'status': 'in_review'},
    after: after ?? {'status': 'awaiting_signature'},
  );

  setUp(() {
    repo = MockAuditRepository();
    when(
      () => repo.list(entity: null, limit: 50, offset: 0),
    ).thenAnswer((_) async => Right([entry()]));
  });

  Future<void> pump(WidgetTester tester, {int pageSize = 50}) async {
    await tester.pumpWidget(
      wrapLocalized(
        RepositoryProvider<AuditRepository>.value(
          value: repo,
          child: Scaffold(body: AuditLogPage(pageSize: pageSize)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder inRow(int id, Finder matching) =>
      find.descendant(of: find.byKey(ValueKey('audit-row-$id')), matching: matching);

  testWidgets('renders action, entity, actor, timestamp and reason', (tester) async {
    when(() => repo.list(entity: null, limit: 50, offset: 0)).thenAnswer(
      (_) async => Right([entry(reason: 'مستند ناقص')]),
    );

    await pump(tester);

    expect(inRow(1, find.text(l10n.auditActionApproveForSigning)), findsOneWidget);
    expect(inRow(1, find.text(l10n.auditEntityCertificate)), findsOneWidget);
    expect(inRow(1, find.text('أحمد')), findsOneWidget);
    expect(inRow(1, find.text('2026-11-25 09:30')), findsOneWidget);
    expect(inRow(1, find.textContaining('مستند ناقص')), findsOneWidget);
  });

  testWidgets('falls back to the unknown-actor label when the actor is null', (tester) async {
    when(
      () => repo.list(entity: null, limit: 50, offset: 0),
    ).thenAnswer((_) async => Right([entry(actorName: null)]));

    await pump(tester);

    expect(inRow(1, find.text(l10n.auditActorUnknown)), findsOneWidget);
  });

  testWidgets('an unknown action falls back to the raw value', (tester) async {
    when(
      () => repo.list(entity: null, limit: 50, offset: 0),
    ).thenAnswer((_) async => Right([entry(action: 'mystery_action')]));

    await pump(tester);

    expect(inRow(1, find.text('mystery_action')), findsOneWidget);
  });

  testWidgets('expanding a row lists its changed fields', (tester) async {
    await pump(tester);
    expect(find.text(l10n.auditChangedFields), findsNothing);

    await tester.tap(find.byKey(const ValueKey('audit-row-1')));
    await tester.pumpAndSettle();

    expect(find.text(l10n.auditChangedFields), findsOneWidget);
    expect(find.text(l10n.auditFieldStatus), findsOneWidget);
    expect(find.text('${l10n.auditBefore}: in_review'), findsOneWidget);
    expect(find.text('${l10n.auditAfter}: awaiting_signature'), findsOneWidget);
  });

  testWidgets('the entity chips re-query with the selected entity', (tester) async {
    when(
      () => repo.list(entity: 'certificate', limit: 50, offset: 0),
    ).thenAnswer((_) async => Right([entry()]));

    await pump(tester);
    await tester.tap(find.byKey(const ValueKey('audit-chip-certificate')));
    await tester.pumpAndSettle();

    verify(() => repo.list(entity: 'certificate', limit: 50, offset: 0)).called(1);
  });

  testWidgets('load more shows only while another page may exist', (tester) async {
    when(
      () => repo.list(entity: null, limit: 2, offset: 0),
    ).thenAnswer((_) async => Right([entry(id: 1), entry(id: 2)]));

    await pump(tester, pageSize: 2);

    expect(find.text(l10n.loadMore), findsOneWidget);
  });

  testWidgets('load more is hidden when the page is short', (tester) async {
    when(
      () => repo.list(entity: null, limit: 2, offset: 0),
    ).thenAnswer((_) async => Right([entry()]));

    await pump(tester, pageSize: 2);

    expect(find.text(l10n.loadMore), findsNothing);
  });

  testWidgets('an empty log shows the empty state', (tester) async {
    when(
      () => repo.list(entity: null, limit: 50, offset: 0),
    ).thenAnswer((_) async => const Right([]));

    await pump(tester);

    expect(find.text(l10n.auditEmpty), findsOneWidget);
  });
}
