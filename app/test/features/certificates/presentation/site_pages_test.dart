import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gawda_app/features/certificates/domain/certificate_files.dart';
import 'package:gawda_app/features/certificates/domain/entities/certificate.dart';
import 'package:gawda_app/features/certificates/domain/entities/certificate_status.dart';
import 'package:gawda_app/features/certificates/domain/repositories/certificates_repository.dart';
import 'package:gawda_app/features/certificates/presentation/bloc/certificate_cubit.dart';
import 'package:gawda_app/features/certificates/presentation/pages/site_dashboard_page.dart';
import 'package:gawda_app/features/certificates/presentation/pages/site_records_page.dart';
import 'package:gawda_app/features/cumulative/domain/entities/quality_grand_total.dart';
import 'package:gawda_app/features/cumulative/domain/repositories/cumulative_repository.dart';
import 'package:gawda_app/features/certificates/domain/certificate_periods.dart';
import 'package:gawda_app/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:gawda_app/features/sites/domain/entities/site.dart';
import 'package:gawda_app/features/sites/domain/repositories/sites_repository.dart';
import 'package:gawda_app/l10n/gen/app_localizations_ar.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/localized_app.dart';

class MockCertificatesRepository extends Mock implements CertificatesRepository {}

class MockSitesRepository extends Mock implements SitesRepository {}

class MockCumulativeRepository extends Mock implements CumulativeRepository {}

class MockDashboardRepository extends Mock implements DashboardRepository {}

const _s1 = Site(id: 's1', code: 'A01', name: 'North Tower', isActive: true);

Certificate _cert(DateTime date, CertificateStatus status, String id) => Certificate(
  id: id,
  siteId: 's1',
  certificateDate: date,
  periodYear: date.year,
  periodMonth: date.month,
  periodHalf: periodHalfOf(date),
  amount: '2500',
  status: status,
  createdBy: 'u1',
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
);

void main() {
  final l10n = AppLocalizationsAr();
  late MockCertificatesRepository certs;
  late MockSitesRepository sites;
  late MockCumulativeRepository cumulative;
  late MockDashboardRepository dashboard;

  setUpAll(() => registerFallbackValue(const PeriodRef(year: 2026, month: 1, half: 1)));

  setUp(() {
    certs = MockCertificatesRepository();
    sites = MockSitesRepository();
    cumulative = MockCumulativeRepository();
    dashboard = MockDashboardRepository();
    when(() => dashboard.periodLateness(any())).thenAnswer((_) async => const Right([]));
    when(() => sites.list()).thenAnswer((_) async => const Right([_s1]));
    // The site dashboard carries the cumulative card, which reads its own
    // figures; these stubs keep this file's subject the certificate views.
    when(() => cumulative.siteTotals()).thenAnswer((_) async => const Right([]));
    when(() => cumulative.grandTotal()).thenAnswer(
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

  Future<CertificateCubit> pump(
    WidgetTester tester,
    Widget page,
    List<Certificate> records,
  ) async {
    when(() => certs.listForSite(any())).thenAnswer((_) async => Right(records));
    final cubit = CertificateCubit(certs, sites);
    addTearDown(cubit.close);
    await cubit.loadSitesAndRecords();
    await tester.pumpWidget(
      wrapLocalized(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<CumulativeRepository>.value(value: cumulative),
            RepositoryProvider<DashboardRepository>.value(value: dashboard),
          ],
          child: BlocProvider.value(value: cubit, child: page),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return cubit;
  }

  group('SiteDashboardPage', () {
    testWidgets('shows the current period certificate with an Arabic status', (tester) async {
      final now = DateTime.now();
      await pump(tester, const SiteDashboardPage(), [_cert(now, CertificateStatus.inReview, 'c1')]);

      expect(find.text(l10n.statusInReview), findsOneWidget);
      expect(find.textContaining('half'), findsNothing);
    });

    testWidgets('shows the empty message when the period has no certificate', (tester) async {
      await pump(tester, const SiteDashboardPage(), []);

      expect(find.text(l10n.noCertificates), findsOneWidget);
      verify(() => certs.listForSite('s1')).called(1);
    });
  });

  group('SiteRecordsPage', () {
    testWidgets('lists certificates with period and status labels', (tester) async {
      await pump(tester, const SiteRecordsPage(), [
        _cert(DateTime(2026, 3, 20), CertificateStatus.approved, 'c1'),
        _cert(DateTime(2026, 4, 2), CertificateStatus.draft, 'c2'),
      ]);

      expect(find.text(l10n.periodLabel(2026, '03', 2)), findsOneWidget);
      expect(find.text(l10n.periodLabel(2026, '04', 1)), findsOneWidget);
      expect(find.text(l10n.statusApproved), findsOneWidget);
      expect(find.text(l10n.statusDraft), findsOneWidget);
    });

    testWidgets('shows the empty state instead of reloading forever', (tester) async {
      await pump(tester, const SiteRecordsPage(), []);

      expect(find.text(l10n.noCertificates), findsOneWidget);
      verify(() => certs.listForSite('s1')).called(1);
    });

    testWidgets('tapping a record opens it and calls onOpen (C1)', (tester) async {
      final c1 = _cert(DateTime(2026, 3, 20), CertificateStatus.returned, 'c1');
      when(() => certs.getById(any())).thenAnswer((_) async => Right(c1));
      when(() => certs.listAttachments(any())).thenAnswer((_) async => const Right([]));
      var opened = 0;
      final cubit = await pump(tester, SiteRecordsPage(onOpen: () => opened++), [c1]);

      await tester.tap(find.text(l10n.statusReturned));
      await tester.pumpAndSettle();

      verify(() => certs.getById('c1')).called(1);
      expect(opened, 1);
      expect((cubit.state as CertificateLoaded).certificate, c1);
    });

    testWidgets('pull to refresh reloads the records (I4)', (tester) async {
      await pump(tester, const SiteRecordsPage(), [
        _cert(DateTime(2026, 3, 20), CertificateStatus.approved, 'c1'),
      ]);

      await tester.fling(find.text(l10n.statusApproved), const Offset(0, 400), 1000);
      await tester.pumpAndSettle();

      verify(() => certs.listForSite('s1')).called(2);
    });
  });
}
