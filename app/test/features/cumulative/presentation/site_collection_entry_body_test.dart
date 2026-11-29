import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gawda_app/core/error/app_failure.dart';
import 'package:gawda_app/core/error/result.dart';
import 'package:gawda_app/features/cumulative/domain/entities/collection_bucket.dart';
import 'package:gawda_app/features/cumulative/domain/entities/site_collection.dart';
import 'package:gawda_app/features/cumulative/domain/entities/site_cumulative_total.dart';
import 'package:gawda_app/features/cumulative/domain/repositories/cumulative_repository.dart';
import 'package:gawda_app/features/cumulative/presentation/bloc/site_collection_cubit.dart';
import 'package:gawda_app/features/cumulative/presentation/pages/site_collection_entry_body.dart';
import 'package:gawda_app/l10n/gen/app_localizations.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/localized_app.dart';

class MockCumulativeRepository extends Mock implements CumulativeRepository {}

const _buckets = [
  CollectionBucket(
    code: 'finance_authority',
    labelAr: 'شؤون مالية',
    countsAsCollected: true,
    sortOrder: 1,
  ),
];

const _totals = SiteCumulativeTotal(
  siteId: 's1',
  siteCode: 'A-01',
  siteName: 'موقع أول',
  openingSettled: '0.00',
  openingUnsettled: '0.00',
  testsSinceCutoff: '0.00',
  testsPending: '0.00',
  collectedSinceCutoff: '600.00',
  testsTotal: '1000.00',
  collectedTotal: '600.00',
  remaining: '400.00',
  testsTotalInclusive: '1000.00',
  remainingInclusive: '400.00',
);

const _letterBytes = [37, 80, 68, 70];

void main() {
  final l10n = lookupAppLocalizations(const Locale('ar'));
  late MockCumulativeRepository repo;

  void whenRecord(Result<SiteCollection> Function() answer) => when(
    () => repo.recordSiteCollection(
      siteId: any(named: 'siteId'),
      collectedOn: any(named: 'collectedOn'),
      amount: any(named: 'amount'),
      reference: any(named: 'reference'),
      declaredCollectedTotal: any(named: 'declaredCollectedTotal'),
      storagePath: any(named: 'storagePath'),
      bytes: any(named: 'bytes'),
      fileName: any(named: 'fileName'),
      mime: any(named: 'mime'),
      sha256Hex: any(named: 'sha256Hex'),
    ),
  ).thenAnswer((_) async => answer());

  setUp(() {
    repo = MockCumulativeRepository();
    when(() => repo.siteTotals()).thenAnswer((_) async => const Right([_totals]));
    when(() => repo.buckets()).thenAnswer((_) async => const Right(_buckets));
    whenRecord(
      () => Right(
        SiteCollection(
          id: 'r9',
          siteId: 's1',
          bucket: 'finance_authority',
          amount: '2500.00',
          collectedOn: DateTime(2026, 11, 20),
        ),
      ),
    );
  });

  Future<void> pumpBody(WidgetTester tester, {String fileName = 'letter.pdf'}) async {
    final cubit = SiteCollectionCubit(repo)..load();
    addTearDown(cubit.close);
    await tester.pumpWidget(
      wrapLocalized(
        Scaffold(
          body: BlocProvider.value(
            value: cubit,
            child: SiteCollectionEntryBody(
              pickLetter: (_) async => (name: fileName, bytes: _letterBytes),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> fillAndAttach(WidgetTester tester, {String declared = ''}) async {
    await tester.enterText(find.byKey(kLetterAmountKey), '2500');
    await tester.enterText(find.byKey(kLetterDeclaredKey), declared);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(kLetterPickFileKey));
  }

  testWidgets('shows the letter fields and the site total, never a bucket or a list', (
    tester,
  ) async {
    await pumpBody(tester);

    expect(find.text(l10n.letterDateLabel), findsOneWidget);
    expect(find.text(l10n.letterAmountLabel), findsOneWidget);
    expect(find.text(l10n.declaredCollectedTotalLabel), findsOneWidget);
    expect(find.text(l10n.letterAttachmentLabel), findsOneWidget);
    expect(find.text(l10n.totalCollected), findsOneWidget);
    expect(find.text('600.00'), findsWidgets);
    expect(find.text(l10n.collectionBucketLabel), findsNothing);
    expect(find.text('شؤون مالية'), findsNothing);
    verifyNever(() => repo.collections(any()));
  });

  testWidgets('a letter cannot be recorded without its scan', (tester) async {
    await pumpBody(tester);
    await tester.enterText(find.byKey(kLetterAmountKey), '2500');

    await tapVisible(tester, find.byKey(kLetterSubmitKey));

    expect(find.text(l10n.attachmentRequired), findsOneWidget);
    verifyNever(
      () => repo.recordSiteCollection(
        siteId: any(named: 'siteId'),
        collectedOn: any(named: 'collectedOn'),
        amount: any(named: 'amount'),
        reference: any(named: 'reference'),
        declaredCollectedTotal: any(named: 'declaredCollectedTotal'),
        storagePath: any(named: 'storagePath'),
        bytes: any(named: 'bytes'),
        fileName: any(named: 'fileName'),
        mime: any(named: 'mime'),
        sha256Hex: any(named: 'sha256Hex'),
      ),
    );
  });

  testWidgets('records the letter with its scan and announces it', (tester) async {
    await pumpBody(tester);
    await fillAndAttach(tester, declared: '90000');
    expect(find.text('letter.pdf'), findsOneWidget);

    await tapVisible(tester, find.byKey(kLetterSubmitKey));

    verify(
      () => repo.recordSiteCollection(
        siteId: 's1',
        collectedOn: any(named: 'collectedOn'),
        amount: '2500',
        reference: null,
        declaredCollectedTotal: '90000',
        storagePath: any(named: 'storagePath', that: startsWith('s1/')),
        bytes: _letterBytes,
        fileName: 'letter.pdf',
        mime: 'application/pdf',
        sha256Hex: sha256.convert(_letterBytes).toString(),
      ),
    ).called(1);
    expect(find.text(l10n.collectionRecorded), findsOneWidget);
  });

  testWidgets('a file that is not a pdf or an image is refused at once', (tester) async {
    await pumpBody(tester, fileName: 'letter.docx');
    await tapVisible(tester, find.byKey(kLetterPickFileKey));

    expect(find.text(l10n.attachmentTypeNotAllowed), findsOneWidget);
    expect(find.text('letter.docx'), findsNothing);
  });

  testWidgets('a declared total that differs warns and still records', (tester) async {
    await pumpBody(tester);
    await fillAndAttach(tester, declared: '625');

    expect(find.text(l10n.declaredVarianceHint('25.00')), findsOneWidget);

    await tapVisible(tester, find.byKey(kLetterSubmitKey));
    expect(find.text(l10n.collectionRecorded), findsOneWidget);
  });

  testWidgets('an unreadable declared total warns and records without it', (tester) async {
    await pumpBody(tester);
    await fillAndAttach(tester, declared: '1,000');

    expect(find.text(l10n.declaredFigureUnreadableHint), findsOneWidget);

    await tapVisible(tester, find.byKey(kLetterSubmitKey));
    verify(
      () => repo.recordSiteCollection(
        siteId: any(named: 'siteId'),
        collectedOn: any(named: 'collectedOn'),
        amount: any(named: 'amount'),
        reference: any(named: 'reference'),
        declaredCollectedTotal: null,
        storagePath: any(named: 'storagePath'),
        bytes: any(named: 'bytes'),
        fileName: any(named: 'fileName'),
        mime: any(named: 'mime'),
        sha256Hex: any(named: 'sha256Hex'),
      ),
    ).called(1);
  });

  testWidgets('a scan already on file says so', (tester) async {
    whenRecord(() => const Left(DuplicateFailure()));
    await pumpBody(tester);
    await fillAndAttach(tester);

    await tapVisible(tester, find.byKey(kLetterSubmitKey));

    expect(find.text(l10n.attachmentDuplicate), findsOneWidget);
    expect(find.text(l10n.collectionRecorded), findsNothing);
  });
}
