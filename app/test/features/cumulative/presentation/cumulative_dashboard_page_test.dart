import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:gawda_app/core/error/app_failure.dart';
import 'package:gawda_app/core/widgets/error_view.dart';
import 'package:gawda_app/core/widgets/loading_view.dart';
import 'package:gawda_app/features/cumulative/domain/entities/quality_grand_total.dart';
import 'package:gawda_app/core/csv/csv_exporter.dart';
import 'package:gawda_app/features/cumulative/domain/entities/site_cumulative_total.dart';
import 'package:gawda_app/features/cumulative/domain/repositories/cumulative_repository.dart';
import 'package:gawda_app/features/cumulative/presentation/pages/cumulative_dashboard_page.dart';
import 'package:gawda_app/features/cumulative/presentation/widgets/collection_rate_ring.dart';
import 'package:gawda_app/features/cumulative/presentation/widgets/grand_total_header.dart';
import 'package:gawda_app/features/cumulative/presentation/widgets/site_comparison_chart.dart';
import 'package:gawda_app/l10n/gen/app_localizations_ar.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fake_csv_exporter.dart';
import '../../../helpers/localized_app.dart';

class MockCumulativeRepository extends Mock implements CumulativeRepository {}

SiteCumulativeTotal row({
  String siteId = 'site-1',
  String siteCode = 'A-01',
  String siteName = 'موقع أول',
  String testsTotal = '800.00',
  String collectedTotal = '600.00',
  String remaining = '200.00',
  String testsPending = '45.00',
}) => SiteCumulativeTotal(
  siteId: siteId,
  siteCode: siteCode,
  siteName: siteName,
  openingSettled: '200.00',
  openingUnsettled: '100.00',
  testsSinceCutoff: '500.00',
  testsPending: testsPending,
  collectedSinceCutoff: '400.00',
  testsTotal: testsTotal,
  collectedTotal: collectedTotal,
  remaining: remaining,
  testsTotalInclusive: testsTotal,
  remainingInclusive: remaining,
);

void main() {
  late MockCumulativeRepository repo;
  final l10n = AppLocalizationsAr();

  const grandTotal = QualityGrandTotal(
    siteCount: 2,
    testsTotal: '1310.00',
    collectedTotal: '1000.00',
    remaining: '310.00',
    testsPending: '45.00',
    testsTotalInclusive: '1310.00',
    remainingInclusive: '310.00',
  );

  setUp(() {
    repo = MockCumulativeRepository();
  });

  Future<void> pump(WidgetTester tester, {CsvExporter? exporter}) async {
    await tester.pumpWidget(
      wrapLocalized(
        RepositoryProvider<CumulativeRepository>.value(
          value: repo,
          child: Scaffold(body: CumulativeDashboardPage(exporter: exporter ?? FakeCsvExporter())),
        ),
      ),
    );
  }

  Finder inRow(String siteId, Finder matching) =>
      find.descendant(of: find.byKey(ValueKey('cumulative-row-$siteId')), matching: matching);

  testWidgets('shows the loading view while both reads are in flight', (tester) async {
    when(() => repo.grandTotal()).thenAnswer((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      return const Right(grandTotal);
    });
    when(() => repo.siteTotals()).thenAnswer((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      return Right([row()]);
    });

    await pump(tester);
    await tester.pump();

    expect(find.byType(LoadingView), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byType(LoadingView), findsNothing);
  });

  testWidgets('shows the three headings and the grand total figures', (tester) async {
    when(() => repo.grandTotal()).thenAnswer((_) async => const Right(grandTotal));
    when(() => repo.siteTotals()).thenAnswer((_) async => Right([row()]));

    await pump(tester);
    await tester.pumpAndSettle();

    expect(find.text(l10n.totalTests), findsWidgets);
    expect(find.text(l10n.totalCollected), findsWidgets);
    expect(find.text(l10n.totalRemaining), findsWidgets);

    Finder inHeader(String amount) =>
        find.descendant(of: find.byType(GrandTotalHeader), matching: find.text(amount));
    expect(inHeader('1,310.00'), findsOneWidget);
    expect(inHeader('1,000.00'), findsOneWidget);
    expect(inHeader('310.00'), findsOneWidget);
  });

  testWidgets('draws the three totals as well as listing them', (tester) async {
    when(() => repo.grandTotal()).thenAnswer((_) async => const Right(grandTotal));
    when(() => repo.siteTotals()).thenAnswer((_) async => Right([row()]));

    await pump(tester);
    await tester.pumpAndSettle();

    expect(find.byType(CollectionRateRing), findsOneWidget);
    expect(find.byType(SiteComparisonChart), findsOneWidget);
  });

  testWidgets('shows one row per site with its own figures', (tester) async {
    when(() => repo.grandTotal()).thenAnswer((_) async => const Right(grandTotal));
    when(() => repo.siteTotals()).thenAnswer(
      (_) async => Right([
        row(),
        row(
          siteId: 'site-2',
          siteCode: 'A-02',
          siteName: 'موقع ثان',
          testsTotal: '510.00',
          collectedTotal: '400.00',
          remaining: '110.00',
        ),
      ]),
    );

    await pump(tester);
    await tester.pumpAndSettle();

    expect(inRow('site-1', find.text('A-01')), findsOneWidget);
    expect(inRow('site-1', find.text('موقع أول')), findsOneWidget);
    expect(inRow('site-1', find.text('800.00')), findsOneWidget);
    expect(inRow('site-2', find.text('110.00')), findsOneWidget);
  });

  testWidgets('marks a negative remainder as overpaid', (tester) async {
    when(() => repo.grandTotal()).thenAnswer((_) async => const Right(grandTotal));
    when(
      () => repo.siteTotals(),
    ).thenAnswer((_) async => Right([row(remaining: '-30.00')]));

    await pump(tester);
    await tester.pumpAndSettle();

    expect(inRow('site-1', find.text('-30.00')), findsOneWidget);
    expect(inRow('site-1', find.text(l10n.overpaidMarker)), findsOneWidget);
  });

  testWidgets('shows the error view with a retry that reloads', (tester) async {
    when(() => repo.grandTotal()).thenAnswer((_) async => const Left(ForbiddenFailure()));
    when(() => repo.siteTotals()).thenAnswer((_) async => Right([row()]));

    await pump(tester);
    await tester.pumpAndSettle();

    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text(l10n.errorForbidden), findsOneWidget);

    when(() => repo.grandTotal()).thenAnswer((_) async => const Right(grandTotal));
    await tester.tap(find.text(l10n.retry));
    await tester.pumpAndSettle();

    expect(find.byType(ErrorView), findsNothing);
    expect(find.text('1,310.00'), findsOneWidget);
  });

  testWidgets('tapping a site card navigates to that site id', (tester) async {
    when(() => repo.grandTotal()).thenAnswer((_) async => const Right(grandTotal));
    when(
      () => repo.siteTotals(),
    ).thenAnswer((_) async => Right([row(siteId: 'site-7')]));

    // The dashboard is the admin root, and the per-site drill-down is a
    // sibling route rather than a child, so it cannot shadow '/admin/sites'.
    final router = GoRouter(
      initialLocation: '/admin',
      routes: [
        GoRoute(
          path: '/admin',
          builder: (context, state) => const Scaffold(body: CumulativeDashboardPage()),
        ),
        GoRoute(
          path: '/admin/finance/:siteId',
          builder: (context, state) =>
              Scaffold(body: Text('site:${state.pathParameters['siteId']}')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      RepositoryProvider<CumulativeRepository>.value(
        value: repo,
        child: wrapLocalizedRouter(router),
      ),
    );
    await tester.pumpAndSettle();

    // The charts sit above the list, so the card may start below the fold.
    final card = find.byKey(const ValueKey('cumulative-row-site-7'));
    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    await tester.tap(card);
    await tester.pumpAndSettle();

    expect(find.text('site:site-7'), findsOneWidget);
  });

  testWidgets('exports the site table as a CSV in name order', (tester) async {
    final exporter = FakeCsvExporter();
    when(() => repo.grandTotal()).thenAnswer((_) async => const Right(grandTotal));
    when(() => repo.siteTotals()).thenAnswer(
      (_) async => Right([
        row(siteId: 's1', siteCode: 'A-01', siteName: 'موقع ثان'),
        row(siteId: 's2', siteCode: 'B-02', siteName: 'موقع أول'),
      ]),
    );
    await pump(tester, exporter: exporter);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text(l10n.exportCsv));
    await tester.tap(find.text(l10n.exportCsv));
    await tester.pumpAndSettle();

    final lines = exporter.csv!.split('\r\n');
    expect(lines.first, startsWith(l10n.siteNameLabel));
    expect(lines[1], startsWith('موقع أول,B-02'));
    expect(lines[2], startsWith('موقع ثان,A-01'));
    expect(exporter.fileName, endsWith('.csv'));
  });
}
