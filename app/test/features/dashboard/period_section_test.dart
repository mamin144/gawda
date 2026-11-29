import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gawda_app/features/certificates/domain/certificate_periods.dart';
import 'package:gawda_app/features/certificates/domain/entities/certificate.dart';
import 'package:gawda_app/features/certificates/domain/entities/certificate_status.dart';
import 'package:gawda_app/features/certificates/domain/repositories/certificates_repository.dart';
import 'package:gawda_app/features/certificates/presentation/certificate_labels.dart';
import 'package:gawda_app/features/dashboard/domain/entities/dashboard_totals.dart';
import 'package:gawda_app/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:gawda_app/features/dashboard/presentation/widgets/period_section.dart';
import 'package:gawda_app/features/sites/domain/entities/site.dart';
import 'package:gawda_app/features/sites/domain/repositories/sites_repository.dart';
import 'package:gawda_app/l10n/gen/app_localizations_ar.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/localized_app.dart';

class MockDashboardRepository extends Mock implements DashboardRepository {}

class MockSitesRepository extends Mock implements SitesRepository {}

class MockCertificatesRepository extends Mock implements CertificatesRepository {}

const _north = Site(id: 's1', code: 'A01', name: 'برج الشمال', isActive: true);
const _south = Site(id: 's2', code: 'B02', name: 'المخزن القديم', isActive: true);

Certificate _cert(String id, String siteId, CertificateStatus status) => Certificate(
  id: id,
  siteId: siteId,
  certificateDate: DateTime(2026, 11, 1),
  periodYear: 2026,
  periodMonth: 11,
  periodHalf: 1,
  amount: '100',
  status: status,
  createdBy: 'u1',
  createdAt: DateTime.utc(2026, 11, 1),
  updatedAt: DateTime.utc(2026, 11, 1),
);

void main() {
  final l10n = AppLocalizationsAr();
  late MockDashboardRepository dashboard;
  late MockSitesRepository sites;
  late MockCertificatesRepository certs;

  setUpAll(() {
    registerFallbackValue(const PeriodRef(year: 2026, month: 11, half: 1));
    registerFallbackValue(CertificateStatus.draft);
  });

  void stub({
    List<StatusCount> counts = const [],
    List<SitePeriodTotal> totals = const [],
    List<PeriodLateness> late = const [],
    List<Certificate> inReview = const [],
    List<Certificate> returned = const [],
  }) {
    when(
      () => dashboard.statusCounts(any(), siteId: any(named: 'siteId')),
    ).thenAnswer((_) async => Right(counts));
    when(
      () => dashboard.sitePeriodTotals(any(), siteId: any(named: 'siteId')),
    ).thenAnswer((_) async => Right(totals));
    when(() => dashboard.periodLateness(any())).thenAnswer((_) async => Right(late));
    when(() => sites.list()).thenAnswer((_) async => const Right([_north, _south]));
    when(
      () => certs.listAll(
        siteIds: any(named: 'siteIds'),
        year: any(named: 'year'),
        month: any(named: 'month'),
        half: any(named: 'half'),
        status: any(named: 'status'),
      ),
    ).thenAnswer((invocation) async {
      final status = invocation.namedArguments[#status] as CertificateStatus;
      return Right(status == CertificateStatus.inReview ? inReview : returned);
    });
  }

  setUp(() {
    dashboard = MockDashboardRepository();
    sites = MockSitesRepository();
    certs = MockCertificatesRepository();
  });

  Future<void> pumpSection(WidgetTester tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: SingleChildScrollView(child: PeriodSection(now: () => DateTime(2026, 11, 20))),
          ),
        ),
        GoRoute(
          path: '/admin/review/:id',
          builder: (_, state) => Text('review ${state.pathParameters['id']}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<DashboardRepository>.value(value: dashboard),
          RepositoryProvider<SitesRepository>.value(value: sites),
          RepositoryProvider<CertificatesRepository>.value(value: certs),
        ],
        child: wrapLocalizedRouter(router),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('every status has a tile, with an explicit zero', (tester) async {
    stub(counts: const [StatusCount(status: CertificateStatus.inReview, count: 2)]);
    await pumpSection(tester);

    for (final status in CertificateStatus.values) {
      final tile = find.byKey(ValueKey('status-tile-${status.toDb()}'));
      expect(tile, findsOneWidget);
      expect(
        find.descendant(of: tile, matching: find.text(certificateStatusLabel(status, l10n))),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: tile,
          matching: find.text(status == CertificateStatus.inReview ? '2' : '0'),
        ),
        findsOneWidget,
        reason: '$status',
      );
    }
  });

  testWidgets('the period totals list each site with its count and amount', (tester) async {
    stub(
      totals: const [
        SitePeriodTotal(
          siteId: 's2',
          siteCode: 'B02',
          siteName: 'المخزن القديم',
          certificateCount: 0,
          totalAmount: '0',
        ),
        SitePeriodTotal(
          siteId: 's1',
          siteCode: 'A01',
          siteName: 'برج الشمال',
          certificateCount: 1,
          totalAmount: '1250.50',
        ),
      ],
    );
    await pumpSection(tester);

    expect(find.text(l10n.dashboardPeriodTotalsTitle), findsOneWidget);
    expect(find.text('1,250.50'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('المخزن القديم').first).dy,
      lessThan(tester.getTopLeft(find.text('برج الشمال').first).dy),
    );
  });

  testWidgets('late sites, certificates in review and returned ones need attention', (
    tester,
  ) async {
    stub(
      late: [
        PeriodLateness(
          siteId: 's2',
          siteCode: 'B02',
          siteName: 'المخزن القديم',
          dueOn: DateTime.utc(2026, 11, 18),
          lateness: Lateness.notSubmitted,
          submittedAt: null,
          hasDraft: false,
        ),
        PeriodLateness(
          siteId: 's1',
          siteCode: 'A01',
          siteName: 'برج الشمال',
          dueOn: DateTime.utc(2026, 11, 18),
          lateness: Lateness.submittedLate,
          submittedAt: DateTime(2026, 11, 19, 10),
          hasDraft: false,
        ),
      ],
      inReview: [_cert('c-review', 's1', CertificateStatus.inReview)],
      returned: [_cert('c-returned', 's2', CertificateStatus.returned)],
    );
    await pumpSection(tester);

    expect(find.text(l10n.dashboardNeedsAttentionTitle), findsOneWidget);
    expect(find.text(l10n.dashboardLateNotSubmitted('18 نوفمبر 2026')), findsOneWidget);
    expect(find.text(l10n.dashboardLateSubmitted('19 نوفمبر 2026')), findsOneWidget);
    expect(find.byKey(const ValueKey('attention-c-review')), findsOneWidget);
    expect(find.byKey(const ValueKey('attention-c-returned')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('attention-c-review')));
    await tester.tap(find.byKey(const ValueKey('attention-c-review')));
    await tester.pumpAndSettle();
    expect(find.text('review c-review'), findsOneWidget);
  });

  testWidgets('nothing to attend to says so', (tester) async {
    stub();
    await pumpSection(tester);

    expect(find.text(l10n.dashboardNeedsAttentionEmpty), findsOneWidget);
  });

  testWidgets('a narrow phone shows the section without overflowing', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    stub(
      counts: const [StatusCount(status: CertificateStatus.approved, count: 12)],
      totals: const [
        SitePeriodTotal(
          siteId: 's1',
          siteCode: 'A01',
          siteName: 'برج الشمال ومبنى الإدارة والمخازن الملحقة',
          certificateCount: 3,
          totalAmount: '123456789.99',
        ),
      ],
    );
    await pumpSection(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('123,456,789.99'), findsOneWidget);
  });
}
