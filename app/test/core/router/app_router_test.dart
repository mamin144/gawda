import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:gawda_app/core/error/app_failure.dart';
import 'package:gawda_app/core/router/app_router.dart';
import 'package:gawda_app/core/theme/app_theme.dart';
import 'package:gawda_app/features/auth/domain/entities/app_user.dart';
import 'package:gawda_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:gawda_app/features/auth/presentation/bloc/session_cubit.dart';
import 'package:gawda_app/features/auth/presentation/pages/login_page.dart';
import 'package:gawda_app/features/admin/presentation/admin_shell.dart';
import 'package:gawda_app/features/certificates/domain/repositories/certificates_repository.dart';
import 'package:gawda_app/features/certificates/domain/certificate_periods.dart';
import 'package:gawda_app/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:gawda_app/features/sites/domain/entities/site.dart';
import 'package:gawda_app/features/sites/domain/repositories/sites_repository.dart';
import 'package:gawda_app/features/certificates/presentation/pages/site_shell.dart';
import 'package:gawda_app/features/cumulative/domain/entities/quality_grand_total.dart';
import 'package:gawda_app/features/cumulative/domain/repositories/cumulative_repository.dart';
import 'package:gawda_app/features/cumulative/presentation/pages/cumulative_dashboard_page.dart';
import 'package:gawda_app/features/sites/presentation/pages/sites_page.dart';
import 'package:gawda_app/features/users/domain/entities/managed_user.dart';
import 'package:gawda_app/features/users/domain/repositories/users_repository.dart';
import 'package:gawda_app/features/users/presentation/pages/users_page.dart';
import 'package:gawda_app/l10n/gen/app_localizations.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockSitesRepository extends Mock implements SitesRepository {}

class MockCertificatesRepository extends Mock implements CertificatesRepository {}

class MockUsersRepository extends Mock implements UsersRepository {}

class MockCumulativeRepository extends Mock implements CumulativeRepository {}

class MockDashboardRepository extends Mock implements DashboardRepository {}

void main() {
  late MockAuthRepository repo;
  late MockSitesRepository sitesRepo;
  late MockCertificatesRepository certsRepo;
  late MockUsersRepository usersRepo;
  late MockCumulativeRepository cumulativeRepo;
  late MockDashboardRepository dashboardRepo;

  const admin = AppUser(id: 'a', fullName: 'مدير (seed)', role: UserRole.admin, isActive: true);
  const site = AppUser(id: 's', fullName: 'موقع (seed)', role: UserRole.siteUser, isActive: true);

  setUpAll(() => registerFallbackValue(const PeriodRef(year: 2026, month: 1, half: 1)));

  setUp(() {
    repo = MockAuthRepository();
    when(() => repo.events).thenAnswer((_) => const Stream.empty());
    when(() => repo.signOut()).thenAnswer((_) async => const Right(null));
    sitesRepo = MockSitesRepository();
    when(() => sitesRepo.list()).thenAnswer((_) async => const Right(<Site>[]));
    certsRepo = MockCertificatesRepository();
    usersRepo = MockUsersRepository();
    when(() => usersRepo.list()).thenAnswer((_) async => const Right(<ManagedUser>[]));
    cumulativeRepo = MockCumulativeRepository();
    dashboardRepo = MockDashboardRepository();
    when(() => dashboardRepo.periodLateness(any())).thenAnswer((_) async => const Right([]));
    when(() => cumulativeRepo.siteTotals()).thenAnswer((_) async => const Right([]));
    // The site shell's entry tab loads the collections form, which reads the
    // bucket reference data.
    when(() => cumulativeRepo.buckets()).thenAnswer((_) async => const Right([]));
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

  Widget buildApp(SessionCubit cubit, GoRouter router) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider<AuthRepository>.value(value: repo),
      RepositoryProvider<SitesRepository>.value(value: sitesRepo),
      RepositoryProvider<CertificatesRepository>.value(value: certsRepo),
      RepositoryProvider<UsersRepository>.value(value: usersRepo),
      RepositoryProvider<CumulativeRepository>.value(value: cumulativeRepo),
      RepositoryProvider<DashboardRepository>.value(value: dashboardRepo),
    ],
    child: BlocProvider<SessionCubit>.value(
      value: cubit,
      child: MaterialApp.router(
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: AppTheme.light(),
        routerConfig: router,
      ),
    ),
  );

  testWidgets('cold start without a session lands on the login page', (tester) async {
    when(() => repo.restoreSession()).thenAnswer((_) async => const Left(NoSessionFailure()));
    final cubit = SessionCubit(repo);
    addTearDown(cubit.close);

    await tester.pumpWidget(buildApp(cubit, buildRouter(cubit)));
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('restored admin session lands on the cumulative dashboard', (tester) async {
    when(() => repo.restoreSession()).thenAnswer((_) async => const Right(admin));
    final cubit = SessionCubit(repo);
    addTearDown(cubit.close);

    await tester.pumpWidget(buildApp(cubit, buildRouter(cubit)));
    await tester.pumpAndSettle();

    expect(find.byType(CumulativeDashboardPage), findsOneWidget);
    expect(find.text('الجودة المالية التراكمية'), findsOneWidget);
  });

  testWidgets('site user navigating to /admin is redirected back to /site', (tester) async {
    when(() => repo.restoreSession()).thenAnswer((_) async => const Right(site));
    final cubit = SessionCubit(repo);
    addTearDown(cubit.close);
    final router = buildRouter(cubit);
    addTearDown(router.dispose);

    await tester.pumpWidget(buildApp(cubit, router));
    await tester.pumpAndSettle();
    expect(find.byType(SiteShell), findsOneWidget);

    router.go('/admin');
    await tester.pumpAndSettle();

    expect(find.byType(SiteShell), findsOneWidget);
    expect(find.byType(CumulativeDashboardPage), findsNothing);
  });

  testWidgets('admin deep link to /admin/users renders the users page inside the shell', (
    tester,
  ) async {
    when(() => repo.restoreSession()).thenAnswer((_) async => const Right(admin));
    final cubit = SessionCubit(repo);
    addTearDown(cubit.close);
    final router = buildRouter(cubit);
    addTearDown(router.dispose);

    await tester.pumpWidget(buildApp(cubit, router));
    await tester.pumpAndSettle();
    expect(find.byType(AdminShell), findsOneWidget);
    expect(find.byType(CumulativeDashboardPage), findsOneWidget);

    router.go('/admin/users');
    await tester.pumpAndSettle();

    expect(find.byType(AdminShell), findsOneWidget);
    expect(find.byType(UsersPage), findsOneWidget);
  });

  testWidgets('admin can open /admin/sites inside the shell', (tester) async {
    when(() => repo.restoreSession()).thenAnswer((_) async => const Right(admin));
    final cubit = SessionCubit(repo);
    addTearDown(cubit.close);
    final router = buildRouter(cubit);
    addTearDown(router.dispose);

    await tester.pumpWidget(buildApp(cubit, router));
    await tester.pumpAndSettle();
    router.go('/admin/sites');
    await tester.pumpAndSettle();

    expect(find.byType(SitesPage), findsOneWidget);
  });

  testWidgets('site user deep-linking /admin/sites is redirected back to /site', (tester) async {
    when(() => repo.restoreSession()).thenAnswer((_) async => const Right(site));
    final cubit = SessionCubit(repo);
    addTearDown(cubit.close);
    final router = buildRouter(cubit);
    addTearDown(router.dispose);

    await tester.pumpWidget(buildApp(cubit, router));
    await tester.pumpAndSettle();
    router.go('/admin/sites');
    await tester.pumpAndSettle();

    expect(find.byType(SiteShell), findsOneWidget);
    expect(find.byType(AdminShell), findsNothing);
  });
}
