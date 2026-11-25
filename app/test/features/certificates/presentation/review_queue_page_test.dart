import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gawda_app/core/error/app_failure.dart';
import 'package:gawda_app/core/error/failure_message.dart';
import 'package:gawda_app/core/theme/app_status_colors.dart';
import 'package:gawda_app/core/theme/app_theme.dart';
import 'package:gawda_app/features/certificates/domain/certificate_periods.dart';
import 'package:gawda_app/features/certificates/domain/entities/certificate.dart';
import 'package:gawda_app/features/certificates/domain/entities/certificate_status.dart';
import 'package:gawda_app/features/certificates/domain/repositories/certificates_repository.dart';
import 'package:gawda_app/features/certificates/presentation/certificate_labels.dart';
import 'package:gawda_app/features/certificates/presentation/pages/review_queue_page.dart';
import 'package:gawda_app/features/sites/domain/entities/site.dart';
import 'package:gawda_app/features/sites/domain/repositories/sites_repository.dart';
import 'package:gawda_app/l10n/gen/app_localizations.dart';
import 'package:gawda_app/l10n/gen/app_localizations_ar.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class MockCertificatesRepository extends Mock implements CertificatesRepository {}

class MockSitesRepository extends Mock implements SitesRepository {}

void main() {
  late MockCertificatesRepository certs;
  late MockSitesRepository sites;
  final l10n = AppLocalizationsAr();

  const alpha = Site(id: 's1', code: 'A-1', name: 'برج الشمال', isActive: true);
  const beta = Site(id: 's2', code: 'B-2', name: 'مستودع الجنوب', isActive: true);

  final pending = Certificate(
    id: 'c1',
    siteId: 's1',
    certificateDate: DateTime.utc(2026, 11, 10),
    periodYear: 2026,
    periodMonth: 11,
    periodHalf: 1,
    amount: '1250.50',
    status: CertificateStatus.inReview,
    createdBy: 'u1',
    submittedAt: DateTime.utc(2026, 11, 11),
    createdAt: DateTime.utc(2026, 11, 10),
    updatedAt: DateTime.utc(2026, 11, 11),
  );

  setUpAll(() {
    registerFallbackValue(CertificateSort.newestByDate);
  });

  setUp(() {
    certs = MockCertificatesRepository();
    sites = MockSitesRepository();
    when(() => sites.list()).thenAnswer((_) async => const Right([alpha, beta]));
    when(
      () => certs.listAll(
        siteIds: any(named: 'siteIds'),
        year: any(named: 'year'),
        month: any(named: 'month'),
        half: any(named: 'half'),
        status: any(named: 'status'),
        sort: any(named: 'sort'),
        limit: any(named: 'limit'),
        offset: any(named: 'offset'),
      ),
    ).thenAnswer((_) async => Right([pending]));
  });

  GoRouter buildRouter() => GoRouter(
    initialLocation: '/admin/review',
    routes: [
      GoRoute(
        path: '/admin/review',
        builder: (context, state) => const Scaffold(body: ReviewQueuePage()),
        routes: [
          GoRoute(
            path: ':id',
            builder: (context, state) =>
                Scaffold(body: Text('detail ${state.pathParameters['id']}')),
          ),
        ],
      ),
    ],
  );

  Future<GoRouter> pumpPage(WidgetTester tester) async {
    final router = buildRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<CertificatesRepository>.value(value: certs),
          RepositoryProvider<SitesRepository>.value(value: sites),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.light(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets('shows the Arabic title and one tile per certificate', (tester) async {
    await pumpPage(tester);

    expect(find.text(l10n.reviewQueueTitle), findsOneWidget);
    expect(find.text(alpha.code), findsOneWidget);
    expect(find.text(periodLabel(2026, 11, 1, l10n)), findsOneWidget);
    expect(find.text('1250.50'), findsOneWidget);
    expect(
      find.text(certificateStatusLabel(CertificateStatus.inReview, l10n)),
      findsOneWidget,
    );
  });

  testWidgets('the status chip uses the needs-review colour', (tester) async {
    await pumpPage(tester);

    final chip = tester.widget<DecoratedBox>(
      find
          .ancestor(
            of: find.text(certificateStatusLabel(CertificateStatus.inReview, l10n)),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect(
      (chip.decoration as BoxDecoration).color,
      AppStatusColors.light().needsReviewContainer,
    );
  });

  testWidgets('queries in-review certificates oldest-submitted first', (tester) async {
    await pumpPage(tester);

    verify(
      () => certs.listAll(
        siteIds: null,
        year: null,
        month: null,
        half: null,
        status: CertificateStatus.inReview,
        sort: CertificateSort.oldestBySubmission,
        limit: any(named: 'limit'),
        offset: 0,
      ),
    ).called(1);
  });

  testWidgets('tapping a tile opens the detail route', (tester) async {
    final router = await pumpPage(tester);

    await tester.tap(find.text(alpha.code));
    await tester.pumpAndSettle();

    expect(router.routerDelegate.currentConfiguration.uri.path, '/admin/review/c1');
    expect(find.text('detail c1'), findsOneWidget);
  });

  testWidgets('shows the empty state when the queue is clear', (tester) async {
    when(
      () => certs.listAll(
        siteIds: any(named: 'siteIds'),
        year: any(named: 'year'),
        month: any(named: 'month'),
        half: any(named: 'half'),
        status: any(named: 'status'),
        sort: any(named: 'sort'),
        limit: any(named: 'limit'),
        offset: any(named: 'offset'),
      ),
    ).thenAnswer((_) async => const Right([]));

    await pumpPage(tester);

    expect(find.text(l10n.reviewQueueEmpty), findsOneWidget);
  });

  testWidgets('shows the mapped failure message and retries', (tester) async {
    when(
      () => certs.listAll(
        siteIds: any(named: 'siteIds'),
        year: any(named: 'year'),
        month: any(named: 'month'),
        half: any(named: 'half'),
        status: any(named: 'status'),
        sort: any(named: 'sort'),
        limit: any(named: 'limit'),
        offset: any(named: 'offset'),
      ),
    ).thenAnswer((_) async => const Left(NetworkFailure()));

    await pumpPage(tester);

    expect(find.text(failureMessage(const NetworkFailure(), l10n)), findsOneWidget);

    await tester.tap(find.text(l10n.retry));
    await tester.pumpAndSettle();

    verify(() => sites.list()).called(2);
  });
}
