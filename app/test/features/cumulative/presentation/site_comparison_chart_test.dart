import 'package:flutter_test/flutter_test.dart';
import 'package:gawda_app/features/cumulative/domain/entities/site_cumulative_total.dart';
import 'package:gawda_app/features/cumulative/presentation/widgets/site_comparison_chart.dart';
import 'package:gawda_app/l10n/gen/app_localizations_ar.dart';

import '../../../helpers/localized_app.dart';

SiteCumulativeTotal row({
  required String siteId,
  required String siteName,
  String siteCode = 'A-01',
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
  final l10n = AppLocalizationsAr();

  testWidgets('heads the chart with what it ranks', (tester) async {
    await tester.pumpWidget(
      wrapLocalized(
        SiteComparisonChart(
          rows: [row(siteId: 's1', siteName: 'SITE_ONE')],
        ),
      ),
    );

    expect(find.text(l10n.topRemainingTitle), findsOneWidget);
  });

  testWidgets('puts the site owing the most at the top', (tester) async {
    await tester.pumpWidget(
      wrapLocalized(
        SiteComparisonChart(
          rows: [
            row(siteId: 's1', siteName: 'SMALL', testsTotal: '500.00', remaining: '100.00'),
            row(siteId: 's2', siteName: 'LARGE', testsTotal: '900.00', remaining: '700.00'),
            row(siteId: 's3', siteName: 'MIDDLE', testsTotal: '600.00', remaining: '400.00'),
          ],
        ),
      ),
    );

    final large = tester.getTopLeft(find.text('LARGE')).dy;
    final middle = tester.getTopLeft(find.text('MIDDLE')).dy;
    final small = tester.getTopLeft(find.text('SMALL')).dy;
    expect(large, lessThan(middle));
    expect(middle, lessThan(small));
  });

  testWidgets('shows only as many sites as it was asked for', (tester) async {
    await tester.pumpWidget(
      wrapLocalized(
        SiteComparisonChart(
          maxRows: 2,
          rows: [
            row(siteId: 's1', siteName: 'SMALL', remaining: '100.00'),
            row(siteId: 's2', siteName: 'LARGE', remaining: '700.00'),
            row(siteId: 's3', siteName: 'MIDDLE', remaining: '400.00'),
          ],
        ),
      ),
    );

    expect(find.text('LARGE'), findsOneWidget);
    expect(find.text('MIDDLE'), findsOneWidget);
    expect(find.text('SMALL'), findsNothing);
  });

  testWidgets('reads out all three totals of a bar, not just the one drawn', (tester) async {
    await tester.pumpWidget(
      wrapLocalized(
        SiteComparisonChart(
          rows: [
            row(
              siteId: 's1',
              siteName: 'SITE_ONE',
              testsTotal: '800.00',
              collectedTotal: '600.00',
              remaining: '200.00',
            ),
          ],
        ),
      ),
    );

    expect(
      find.bySemanticsLabel(
        l10n.chartSiteSemantics('SITE_ONE', '800.00', '600.00', '200.00'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('marks a site that was paid more than it was tested for', (tester) async {
    await tester.pumpWidget(
      wrapLocalized(
        SiteComparisonChart(
          rows: [
            row(
              siteId: 's1',
              siteName: 'SITE_ONE',
              testsTotal: '800.00',
              collectedTotal: '1200.00',
              remaining: '-400.00',
            ),
          ],
        ),
      ),
    );

    expect(find.text(l10n.overpaidMarker), findsOneWidget);
  });

  testWidgets('draws nothing at all when there are no sites', (tester) async {
    await tester.pumpWidget(wrapLocalized(const SiteComparisonChart(rows: [])));

    expect(find.text(l10n.topRemainingTitle), findsNothing);
  });

  testWidgets('an amount the database could not have produced does not take the chart down', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapLocalized(
        SiteComparisonChart(
          rows: [
            row(siteId: 's1', siteName: 'BROKEN', testsTotal: 'not-a-number', remaining: 'n/a'),
            row(siteId: 's2', siteName: 'SOUND', testsTotal: '900.00', remaining: '700.00'),
          ],
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('SOUND'), findsOneWidget);
    expect(find.text('BROKEN'), findsOneWidget);
  });
}
