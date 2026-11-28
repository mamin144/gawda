import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gawda_app/core/error/app_failure.dart';
import 'package:gawda_app/core/widgets/error_view.dart';
import 'package:gawda_app/features/cumulative/domain/entities/quality_grand_total.dart';
import 'package:gawda_app/features/cumulative/domain/entities/site_cumulative_total.dart';
import 'package:gawda_app/features/cumulative/domain/repositories/cumulative_repository.dart';
import 'package:gawda_app/features/cumulative/presentation/widgets/site_cumulative_card.dart';
import 'package:gawda_app/l10n/gen/app_localizations_ar.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/localized_app.dart';

class MockCumulativeRepository extends Mock implements CumulativeRepository {}

SiteCumulativeTotal row({
  String siteId = 'site-1',
  String siteCode = 'A-01',
  String siteName = 'OWN_SITE',
  String testsTotal = '800.00',
  String collectedTotal = '600.00',
  String remaining = '200.00',
}) => SiteCumulativeTotal(
  siteId: siteId,
  siteCode: siteCode,
  siteName: siteName,
  openingSettled: '200.00',
  openingUnsettled: '100.00',
  testsSinceCutoff: '500.00',
  testsPending: '45.00',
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
    siteCount: 1,
    testsTotal: '800.00',
    collectedTotal: '600.00',
    remaining: '200.00',
    testsPending: '45.00',
    testsTotalInclusive: '800.00',
    remainingInclusive: '200.00',
  );

  setUp(() {
    repo = MockCumulativeRepository();
    when(() => repo.grandTotal()).thenAnswer((_) async => const Right(grandTotal));
  });

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      wrapLocalized(
        RepositoryProvider<CumulativeRepository>.value(
          value: repo,
          child: const Scaffold(body: SiteCumulativeCard()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder inBlock(String siteId, Finder matching) =>
      find.descendant(of: find.byKey(ValueKey('site-cumulative-$siteId')), matching: matching);

  testWidgets('shows the three cumulative figures of the site the user may see', (tester) async {
    when(() => repo.siteTotals()).thenAnswer((_) async => Right([row()]));

    await pump(tester);

    expect(find.text(l10n.totalTests), findsOneWidget);
    expect(find.text(l10n.totalCollected), findsOneWidget);
    expect(find.text(l10n.totalRemaining), findsOneWidget);
    expect(inBlock('site-1', find.text('800.00')), findsOneWidget);
    expect(inBlock('site-1', find.text('600.00')), findsOneWidget);
    expect(inBlock('site-1', find.text('200.00')), findsOneWidget);
  });

  testWidgets('reads with no site filter, so RLS alone decides which site answers', (tester) async {
    when(() => repo.siteTotals()).thenAnswer((_) async => Right([row()]));

    await pump(tester);

    verify(() => repo.siteTotals(siteId: null)).called(1);
  });

  testWidgets('renders every site when the user is mapped to more than one', (tester) async {
    when(() => repo.siteTotals()).thenAnswer(
      (_) async => Right([
        row(),
        row(
          siteId: 'site-2',
          siteCode: 'A-02',
          siteName: 'SECOND_SITE',
          testsTotal: '510.00',
          collectedTotal: '400.00',
          remaining: '110.00',
        ),
      ]),
    );

    await pump(tester);

    expect(inBlock('site-1', find.text('A-01')), findsOneWidget);
    expect(inBlock('site-2', find.text('A-02')), findsOneWidget);
    expect(inBlock('site-1', find.text('800.00')), findsOneWidget);
    expect(inBlock('site-2', find.text('110.00')), findsOneWidget);
  });

  testWidgets('marks a site that was paid more than it was tested for', (tester) async {
    when(() => repo.siteTotals()).thenAnswer((_) async => Right([row(remaining: '-30.00')]));

    await pump(tester);

    expect(inBlock('site-1', find.text('-30.00')), findsOneWidget);
    expect(inBlock('site-1', find.text(l10n.overpaidMarker)), findsOneWidget);
  });

  testWidgets('shows the error with a retry that reloads', (tester) async {
    when(() => repo.siteTotals()).thenAnswer((_) async => const Left(ForbiddenFailure()));

    await pump(tester);

    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text(l10n.errorForbidden), findsOneWidget);

    when(() => repo.siteTotals()).thenAnswer((_) async => Right([row()]));
    await tester.tap(find.text(l10n.retry));
    await tester.pumpAndSettle();

    expect(find.byType(ErrorView), findsNothing);
    expect(inBlock('site-1', find.text('800.00')), findsOneWidget);
  });
}
