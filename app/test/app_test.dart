import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gawda_app/app.dart';
import 'package:gawda_app/core/error/app_failure.dart';
import 'package:gawda_app/features/auth/domain/entities/app_user.dart';
import 'package:gawda_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:gawda_app/features/auth/presentation/pages/login_page.dart';
import 'package:gawda_app/features/admin/presentation/admin_shell.dart';
import 'package:gawda_app/features/audit/domain/repositories/audit_repository.dart';
import 'package:gawda_app/features/certificates/domain/repositories/certificates_repository.dart';
import 'package:gawda_app/features/cumulative/domain/entities/quality_grand_total.dart';
import 'package:gawda_app/features/cumulative/domain/repositories/cumulative_repository.dart';
import 'package:gawda_app/features/cumulative/presentation/pages/cumulative_dashboard_page.dart';
import 'package:gawda_app/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:gawda_app/features/sites/domain/repositories/sites_repository.dart';
import 'package:gawda_app/features/users/domain/repositories/users_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockSitesRepository extends Mock implements SitesRepository {}

class MockCertificatesRepository extends Mock implements CertificatesRepository {}

class MockUsersRepository extends Mock implements UsersRepository {}

class MockAuditRepository extends Mock implements AuditRepository {}

class MockCumulativeRepository extends Mock implements CumulativeRepository {}

class MockDashboardRepository extends Mock implements DashboardRepository {}

void main() {
  late MockAuthRepository repo;
  final sitesRepo = MockSitesRepository();
  final usersRepo = MockUsersRepository();
  final certsRepo = MockCertificatesRepository();
  final auditRepo = MockAuditRepository();
  final cumulativeRepo = MockCumulativeRepository();
  final dashboardRepo = MockDashboardRepository();

  App buildApp() => App(
    repo: repo,
    sitesRepo: sitesRepo,
    usersRepo: usersRepo,
    certsRepo: certsRepo,
    auditRepo: auditRepo,
    cumulativeRepo: cumulativeRepo,
    dashboardRepo: dashboardRepo,
  );

  const admin = AppUser(id: 'a', fullName: 'مدير (seed)', role: UserRole.admin, isActive: true);

  setUp(() {
    repo = MockAuthRepository();
    when(() => repo.events).thenAnswer((_) => const Stream.empty());
    when(() => repo.signOut()).thenAnswer((_) async => const Right(null));
    // The admin root is the cumulative dashboard, so booting there reads the
    // cumulative repository.
    when(() => cumulativeRepo.siteTotals()).thenAnswer((_) async => const Right([]));
    when(() => cumulativeRepo.grandTotal()).thenAnswer(
      (_) async => const Right(
        QualityGrandTotal(
          siteCount: 0,
          testsTotal: '0.00',
          collectedTotal: '0.00',
          remaining: '0.00',
          testsPending: '0.00',
          testsTotalInclusive: '0.00',
          remainingInclusive: '0.00',
        ),
      ),
    );
  });

  testWidgets('App boots to the Arabic RTL login when no session exists', (tester) async {
    when(() => repo.restoreSession()).thenAnswer((_) async => const Left(NoSessionFailure()));

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(LoginPage))),
      TextDirection.rtl,
    );
  });

  testWidgets('App boots to the cumulative dashboard when an admin session is restored', (
    tester,
  ) async {
    when(() => repo.restoreSession()).thenAnswer((_) async => const Right(admin));

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.byType(CumulativeDashboardPage), findsOneWidget);
  });

  testWidgets('App provides the sites and users repositories to the admin shell', (tester) async {
    when(() => repo.restoreSession()).thenAnswer((_) async => const Right(admin));

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    final shell = tester.element(find.byType(AdminShell));
    expect(shell.read<SitesRepository>(), same(sitesRepo));
    expect(shell.read<UsersRepository>(), same(usersRepo));
  });

  testWidgets('ConfigErrorApp shows the Arabic configuration error', (tester) async {
    await tester.pumpWidget(const ConfigErrorApp());
    await tester.pumpAndSettle();

    expect(find.text('إعدادات التطبيق غير مكتملة. تواصل مع المسؤول'), findsOneWidget);
  });
}
