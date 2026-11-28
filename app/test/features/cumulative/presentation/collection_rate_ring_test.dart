import 'package:flutter_test/flutter_test.dart';
import 'package:gawda_app/features/cumulative/presentation/widgets/collection_rate_ring.dart';
import 'package:gawda_app/l10n/gen/app_localizations_ar.dart';

import '../../../helpers/localized_app.dart';

void main() {
  final l10n = AppLocalizationsAr();

  testWidgets('shows the collected share of the tested total as a percent', (tester) async {
    await tester.pumpWidget(
      wrapLocalized(
        const CollectionRateRing(
          testsTotal: '800.00',
          collectedTotal: '600.00',
          remaining: '200.00',
        ),
      ),
    );

    expect(find.text(l10n.collectionRatePercent(75)), findsOneWidget);
  });

  testWidgets('labels both figures in the legend, so colour is never the only cue', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapLocalized(
        const CollectionRateRing(
          testsTotal: '800.00',
          collectedTotal: '600.00',
          remaining: '200.00',
        ),
      ),
    );

    expect(find.text(l10n.totalCollected), findsOneWidget);
    expect(find.text(l10n.totalRemaining), findsOneWidget);
    expect(find.text('600.00'), findsOneWidget);
    expect(find.text('200.00'), findsOneWidget);
  });

  testWidgets('a period with nothing tested shows no percent rather than a zero ring', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapLocalized(
        const CollectionRateRing(testsTotal: '0.00', collectedTotal: '0.00', remaining: '0.00'),
      ),
    );

    expect(find.text(l10n.collectionRatePercent(0)), findsNothing);
    expect(find.text(kCollectionRateUnavailableGlyph), findsOneWidget);
  });

  testWidgets('an overpaid total reads above a hundred and says so', (tester) async {
    await tester.pumpWidget(
      wrapLocalized(
        const CollectionRateRing(
          testsTotal: '800.00',
          collectedTotal: '1200.00',
          remaining: '-400.00',
        ),
      ),
    );

    expect(find.text(l10n.collectionRatePercent(150)), findsOneWidget);
    expect(find.text(l10n.overpaidMarker), findsOneWidget);
  });

  testWidgets('the rate is announced, not only drawn', (tester) async {
    await tester.pumpWidget(
      wrapLocalized(
        const CollectionRateRing(
          testsTotal: '800.00',
          collectedTotal: '600.00',
          remaining: '200.00',
        ),
      ),
    );

    expect(
      find.bySemanticsLabel('${l10n.collectionRate} ${l10n.collectionRatePercent(75)}'),
      findsOneWidget,
    );
  });

  testWidgets('an amount the database could not have produced degrades instead of crashing', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapLocalized(
        const CollectionRateRing(
          testsTotal: 'not-a-number',
          collectedTotal: '600.00',
          remaining: '200.00',
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text(kCollectionRateUnavailableGlyph), findsOneWidget);
  });
}
