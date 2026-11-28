import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gawda_app/core/error/app_failure.dart';
import 'package:gawda_app/features/cumulative/domain/entities/collection_bucket.dart';
import 'package:gawda_app/features/cumulative/domain/entities/site_collection.dart';
import 'package:gawda_app/features/cumulative/domain/entities/site_cumulative_total.dart';
import 'package:gawda_app/features/cumulative/domain/entities/site_opening_balance.dart';
import 'package:gawda_app/features/cumulative/domain/repositories/cumulative_repository.dart';
import 'package:gawda_app/features/cumulative/presentation/pages/site_finance_page.dart';
import 'package:gawda_app/l10n/gen/app_localizations_ar.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/localized_app.dart';

class MockCumulativeRepository extends Mock implements CumulativeRepository {}

const _siteId = 'site-1';
final l10n = AppLocalizationsAr();

const _buckets = [
  CollectionBucket(
    code: 'budget_1',
    labelAr: 'الموازنة الأولى',
    countsAsCollected: true,
    sortOrder: 1,
  ),
  CollectionBucket(code: 'surplus', labelAr: 'فائض عام', countsAsCollected: false, sortOrder: 2),
];

const _totals = SiteCumulativeTotal(
  siteId: _siteId,
  siteCode: 'A-01',
  siteName: 'موقع أول',
  openingSettled: '200.00',
  openingUnsettled: '100.00',
  testsSinceCutoff: '500.00',
  testsPending: '45.00',
  collectedSinceCutoff: '400.00',
  testsTotal: '800.00',
  collectedTotal: '600.00',
  remaining: '200.00',
  testsTotalInclusive: '800.00',
  remainingInclusive: '200.00',
);

final _opening = SiteOpeningBalance(
  siteId: _siteId,
  cutoffDate: DateTime.utc(2024, 12, 31),
  worksToCutoff: '1000.00',
  settledFirst: '600.00',
  settledSecond: '300.00',
);

final _collections = [
  SiteCollection(
    id: 'col-1',
    siteId: _siteId,
    bucket: 'budget_1',
    amount: '400.00',
    collectedOn: DateTime.utc(2025, 3, 1),
    reference: 'س-12',
  ),
];

void main() {
  late MockCumulativeRepository repo;

  setUpAll(() {
    registerFallbackValue(_collections.first);
    registerFallbackValue(_opening);
  });

  setUp(() {
    repo = MockCumulativeRepository();
    when(() => repo.siteTotals(siteId: _siteId)).thenAnswer((_) async => const Right([_totals]));
    when(() => repo.openingBalance(_siteId)).thenAnswer((_) async => Right(_opening));
    when(() => repo.buckets()).thenAnswer((_) async => const Right(_buckets));
    when(() => repo.collections(_siteId)).thenAnswer((_) async => Right(_collections));
  });

  Future<void> pump(WidgetTester tester) async {
    // The screen is taller than the default 800x600 test surface; without a
    // taller one, the add button sits off-screen and cannot be tapped.
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      wrapLocalized(
        RepositoryProvider<CumulativeRepository>.value(
          value: repo,
          child: const SiteFinancePage(siteId: _siteId),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('SiteFinancePage', () {
    testWidgets('renders the four money fields and the two date pickers', (tester) async {
      await pump(tester);

      for (final label in [
        l10n.worksToCutoffLabel,
        l10n.settledFirstLabel,
        l10n.settledSecondLabel,
        l10n.collectionAmountLabel,
      ]) {
        expect(find.widgetWithText(TextFormField, label), findsOneWidget, reason: label);
      }

      expect(find.text(l10n.cutoffDateLabel), findsOneWidget);
      expect(find.text(l10n.collectionDateLabel), findsOneWidget);
      expect(find.text('2024-12-31'), findsOneWidget);
    });

    testWidgets('the opening balance fields are filled from the stored balance', (tester) async {
      await pump(tester);

      expect(find.widgetWithText(TextFormField, '1000.00'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, '600.00'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, '300.00'), findsOneWidget);
    });

    testWidgets('a non-numeric amount is rejected with the Arabic message', (tester) async {
      await pump(tester);

      await tester.enterText(
        find.widgetWithText(TextFormField, l10n.collectionAmountLabel),
        'كتابة',
      );
      await tester.tap(find.text(l10n.collectionAddButton));
      await tester.pumpAndSettle();

      expect(find.text(l10n.collectionAmountInvalid), findsOneWidget);
      verifyNever(() => repo.addCollection(any()));
    });

    testWidgets('settled parts above the works total are refused locally', (tester) async {
      await pump(tester);

      await tester.enterText(
        find.widgetWithText(TextFormField, l10n.worksToCutoffLabel),
        '100',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, l10n.settledFirstLabel),
        '60',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, l10n.settledSecondLabel),
        '60',
      );
      await tester.tap(find.text(l10n.save));
      await tester.pumpAndSettle();

      expect(find.text(l10n.errorSettledExceedsWorks), findsOneWidget);
      verifyNever(() => repo.saveOpeningBalance(any()));
    });

    testWidgets('the bucket dropdown lists the buckets from the database', (tester) async {
      await pump(tester);

      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();

      for (final bucket in _buckets) {
        expect(find.text(bucket.labelAr), findsWidgets, reason: bucket.code);
      }
      expect(find.text('المحصل من الموازنة الأولى'), findsNothing);
    });

    testWidgets('each stored receipt is listed with its amount', (tester) async {
      await pump(tester);

      expect(find.byKey(const ValueKey('collection-col-1')), findsOneWidget);
      expect(find.text('400.00'), findsWidgets);
      expect(find.text('س-12'), findsOneWidget);
    });

    testWidgets('a failing read shows the error view and retries', (tester) async {
      when(() => repo.collections(_siteId)).thenAnswer((_) async => const Left(ForbiddenFailure()));
      await pump(tester);

      expect(find.text(l10n.errorForbidden), findsOneWidget);

      when(() => repo.collections(_siteId)).thenAnswer((_) async => Right(_collections));
      await tester.tap(find.text(l10n.retry));
      await tester.pumpAndSettle();

      expect(find.text(l10n.errorForbidden), findsNothing);
      expect(find.byKey(const ValueKey('collection-col-1')), findsOneWidget);
    });
  });
}
