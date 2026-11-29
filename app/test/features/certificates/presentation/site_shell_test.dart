import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gawda_app/features/auth/domain/entities/app_user.dart';
import 'package:gawda_app/features/auth/presentation/bloc/session_cubit.dart';
import 'package:gawda_app/features/certificates/domain/repositories/certificates_repository.dart';
import 'package:gawda_app/features/certificates/presentation/pages/site_shell.dart';
import 'package:gawda_app/features/certificates/presentation/widgets/period_picker.dart';
import 'package:gawda_app/features/cumulative/domain/entities/collection_bucket.dart';
import 'package:gawda_app/features/cumulative/domain/entities/quality_grand_total.dart';
import 'package:gawda_app/features/cumulative/domain/entities/site_cumulative_total.dart';
import 'package:gawda_app/features/cumulative/domain/repositories/cumulative_repository.dart';
import 'package:gawda_app/features/cumulative/presentation/pages/site_collection_entry_body.dart';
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

class MockSessionCubit extends Mock implements SessionCubit {}

class MockDashboardRepository extends Mock implements DashboardRepository {}

const _s1 = Site(id: 's1', code: 'A01', name: 'North Tower', isActive: true);

const _totals = SiteCumulativeTotal(
  siteId: 's1',
  siteCode: 'A01',
  siteName: 'North Tower',
  openingSettled: '0.00',
  openingUnsettled: '0.00',
  testsSinceCutoff: '1000.00',
  testsPending: '50.00',
  collectedSinceCutoff: '600.00',
  testsTotal: '1000.00',
  collectedTotal: '600.00',
  remaining: '400.00',
  testsTotalInclusive: '1050.00',
  remainingInclusive: '450.00',
);

void main() {
  final l10n = AppLocalizationsAr();
  late MockCertificatesRepository certs;
  late MockSitesRepository sites;
  late MockCumulativeRepository cumulative;
  late MockSessionCubit session;
  late MockDashboardRepository dashboard;

  setUpAll(() => registerFallbackValue(const PeriodRef(year: 2026, month: 1, half: 1)));

  setUp(() {
    certs = MockCertificatesRepository();
    sites = MockSitesRepository();
    cumulative = MockCumulativeRepository();
    session = MockSessionCubit();
    dashboard = MockDashboardRepository();
    when(() => dashboard.periodLateness(any())).thenAnswer((_) async => const Right([]));
    const user = AppUser(id: 'u1', fullName: 'Site', role: UserRole.siteUser, isActive: true);
    when(() => session.state).thenReturn(const SessionAuthenticated(user));
    when(() => session.stream).thenAnswer((_) => const Stream.empty());
    when(() => session.close()).thenAnswer((_) async {});
    when(() => sites.list()).thenAnswer((_) async => const Right([_s1]));
    when(() => certs.listForSite(any())).thenAnswer((_) async => const Right([]));
    when(() => cumulative.siteTotals()).thenAnswer((_) async => const Right([_totals]));
    // The dashboard tab's card reads the grand total.
    when(() => cumulative.grandTotal()).thenAnswer(
      (_) async => const Right(
        QualityGrandTotal(
          siteCount: 1,
          testsTotal: '1000.00',
          collectedTotal: '600.00',
          remaining: '400.00',
          testsPending: '50.00',
          testsTotalInclusive: '1050.00',
          remainingInclusive: '450.00',
        ),
      ),
    );
    when(() => cumulative.buckets()).thenAnswer(
      (_) async => const Right([
        CollectionBucket(
          code: 'finance_authority',
          labelAr: 'شؤون مالية',
          countsAsCollected: true,
          sortOrder: 1,
        ),
      ]),
    );
  });

  Future<void> openEntryTab(WidgetTester tester) async {
    await tester.pumpWidget(
      wrapLocalized(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<CertificatesRepository>.value(value: certs),
            RepositoryProvider<SitesRepository>.value(value: sites),
            RepositoryProvider<CumulativeRepository>.value(value: cumulative),
            RepositoryProvider<DashboardRepository>.value(value: dashboard),
          ],
          child: BlocProvider<SessionCubit>.value(value: session, child: const SiteShell()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.siteTabEntry).last);
    await tester.pumpAndSettle();
  }

  testWidgets('the entry tab holds a tests form and a collections form', (tester) async {
    await openEntryTab(tester);

    expect(find.byKey(kTestsTabKey), findsOneWidget);
    expect(find.byKey(kCollectionsTabKey), findsOneWidget);
    expect(find.text(l10n.entryTabTests), findsOneWidget);
    expect(find.text(l10n.entryTabCollections), findsOneWidget);
  });

  testWidgets('the tests form compares against the inclusive tests total', (tester) async {
    await openEntryTab(tester);

    expect(find.byType(PeriodPicker), findsOneWidget);
    expect(find.text('1,050.00'), findsOneWidget);
  });

  testWidgets('the collections tab opens the letter form', (tester) async {
    await openEntryTab(tester);

    await tester.tap(find.byKey(kCollectionsTabKey));
    await tester.pumpAndSettle();

    expect(find.byType(SiteCollectionEntryBody), findsOneWidget);
    expect(find.text(l10n.letterAmountLabel), findsOneWidget);
  });
}
