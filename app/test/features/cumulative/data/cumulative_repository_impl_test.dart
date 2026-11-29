import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gawda_app/core/error/app_failure.dart';
import 'package:gawda_app/core/error/result.dart';
import 'package:gawda_app/features/cumulative/data/repositories/cumulative_repository_impl.dart';
import 'package:gawda_app/features/cumulative/data/services/cumulative_service.dart';
import 'package:gawda_app/features/cumulative/domain/entities/collection_attachment.dart';
import 'package:gawda_app/features/cumulative/domain/entities/collection_bucket.dart';
import 'package:gawda_app/features/cumulative/domain/entities/quality_grand_total.dart';
import 'package:gawda_app/features/cumulative/domain/entities/site_collection.dart';
import 'package:gawda_app/features/cumulative/domain/entities/site_cumulative_total.dart';
import 'package:gawda_app/features/cumulative/domain/entities/site_opening_balance.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockCumulativeService extends Mock implements CumulativeService {}

// The three figures as `public.site_cumulative_totals` returns them: money
// already text, scale 2 preserved.
const rowA = {
  'site_id': 's1',
  'site_code': 'A01',
  'site_name': 'موقع أ',
  'opening_settled': '500.00',
  'opening_unsettled': '500.00',
  'tests_since_cutoff': '500.00',
  'tests_pending': '50.00',
  'collected_since_cutoff': '380.00',
  'tests_total': '1000.00',
  'collected_total': '880.00',
  'remaining': '120.00',
  'tests_total_inclusive': '1050.00',
  'remaining_inclusive': '170.00',
};

// A site with no opening balance row: its empty aggregates arrive as '0', and
// it was paid more than it was tested for.
const rowB = {
  'site_id': 's2',
  'site_code': 'B02',
  'site_name': 'موقع ب',
  'opening_settled': '0',
  'opening_unsettled': '0',
  'tests_since_cutoff': '10.00',
  'tests_pending': '0',
  'collected_since_cutoff': '40.00',
  'tests_total': '10.00',
  'collected_total': '40.00',
  'remaining': '-30.00',
  'tests_total_inclusive': '10.00',
  'remaining_inclusive': '-30.00',
};

// The letter scan behind a receipt, as `public.collection_attachments` returns
// it. uploaded_by and the soft-delete columns are the owner's side of the
// table; the entity carries only what a client may read back about its file.
const attRow = {
  'id': 'a1',
  'collection_id': 'r1',
  'storage_path': 's1/2026/11/2/a1.pdf',
  'file_name': 'letter.pdf',
  'mime': 'application/pdf',
  'size_bytes': 3,
  'sha256': 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
  'uploaded_at': '2026-11-21T09:00:00Z',
};

const sha = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';

void main() {
  late MockCumulativeService service;
  late CumulativeRepositoryImpl repo;

  setUpAll(() {
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(<String, dynamic>{});
  });

  setUp(() {
    service = MockCumulativeService();
    repo = CumulativeRepositoryImpl(service);
  });

  group('siteTotals', () {
    test('maps the rows to entities keeping the service order', () async {
      when(() => service.fetchSiteTotals(siteId: null)).thenAnswer((_) async => [rowA, rowB]);

      final result = await repo.siteTotals();

      expect(result.isRight(), isTrue);
      final totals = result.getOrElse((_) => []);
      expect(totals.map((t) => t.siteCode), ['A01', 'B02']);
      expect(
        totals.first,
        const SiteCumulativeTotal(
          siteId: 's1',
          siteCode: 'A01',
          siteName: 'موقع أ',
          openingSettled: '500.00',
          openingUnsettled: '500.00',
          testsSinceCutoff: '500.00',
          testsPending: '50.00',
          collectedSinceCutoff: '380.00',
          testsTotal: '1000.00',
          collectedTotal: '880.00',
          remaining: '120.00',
          testsTotalInclusive: '1050.00',
          remainingInclusive: '170.00',
        ),
      );
    });

    test('the inclusive totals come from their own columns', () async {
      when(() => service.fetchSiteTotals(siteId: null)).thenAnswer((_) async => [rowA, rowB]);

      final totals = (await repo.siteTotals()).getOrElse((_) => []);

      // The owner asked for the cumulative tests figure twice: once counting
      // the certificates still under review and once without them. The
      // inclusive pair is raised by the pending amount and nothing else.
      expect(totals.first.testsTotalInclusive, '1050.00');
      expect(totals.first.remainingInclusive, '170.00');
      expect(totals[1].testsTotalInclusive, '10.00');
      expect(totals[1].remainingInclusive, '-30.00');
    });

    test('a negative remainder is overpaid, a positive one is not', () async {
      when(() => service.fetchSiteTotals(siteId: null)).thenAnswer((_) async => [rowA, rowB]);

      final totals = (await repo.siteTotals()).getOrElse((_) => []);

      expect(totals[1].remaining, '-30.00');
      expect(totals[1].isOverpaid, isTrue);
      expect(totals.first.isOverpaid, isFalse);
    });

    test('a settled site whose remainder is 0.00 is not overpaid', () {
      const settled = SiteCumulativeTotal(
        siteId: 's3',
        siteCode: 'C03',
        siteName: 'موقع ج',
        openingSettled: '300.00',
        openingUnsettled: '200.00',
        testsSinceCutoff: '0',
        testsPending: '0',
        collectedSinceCutoff: '0',
        testsTotal: '300.00',
        collectedTotal: '300.00',
        remaining: '0.00',
        testsTotalInclusive: '300.00',
        remainingInclusive: '0.00',
      );

      expect(settled.isOverpaid, isFalse);
    });

    test('a forbidden read becomes ForbiddenFailure', () async {
      when(
        () => service.fetchSiteTotals(siteId: null),
      ).thenThrow(const PostgrestException(message: 'permission denied', code: '42501'));

      final result = await repo.siteTotals();

      expect(result.isLeft(), isTrue);
      expect(result.getLeft().toNullable(), isA<ForbiddenFailure>());
    });

    test('siteId narrows the call', () async {
      when(() => service.fetchSiteTotals(siteId: 's2')).thenAnswer((_) async => [rowB]);

      final totals = (await repo.siteTotals(siteId: 's2')).getOrElse((_) => []);

      expect(totals.map((t) => t.siteCode), ['B02']);
      verify(() => service.fetchSiteTotals(siteId: 's2')).called(1);
    });
  });

  group('grandTotal', () {
    test('maps the single row the function returns', () async {
      when(service.fetchGrandTotal).thenAnswer(
        (_) async => [
          {
            'site_count': 3,
            'tests_total': '1310.00',
            'collected_total': '1220.00',
            'remaining': '90.00',
            'tests_pending': '50.00',
            'tests_total_inclusive': '1360.00',
            'remaining_inclusive': '140.00',
          },
        ],
      );

      final result = await repo.grandTotal();

      expect(result.isRight(), isTrue);
      expect(
        result.getOrElse((_) => throw StateError('no total')),
        const QualityGrandTotal(
          siteCount: 3,
          testsTotal: '1310.00',
          collectedTotal: '1220.00',
          remaining: '90.00',
          testsPending: '50.00',
          testsTotalInclusive: '1360.00',
          remainingInclusive: '140.00',
        ),
      );
    });

    test('a caller who may see no site still gets one total of zeros', () async {
      when(service.fetchGrandTotal).thenAnswer((_) async => const []);

      final total = (await repo.grandTotal()).getOrElse((_) => throw StateError('no total'));

      expect(
        total,
        const QualityGrandTotal(
          siteCount: 0,
          testsTotal: '0',
          collectedTotal: '0',
          remaining: '0',
          testsPending: '0',
          testsTotalInclusive: '0',
          remainingInclusive: '0',
        ),
      );
    });
  });

  group('collectionSummary', () {
    test('maps every bucket, the empty ones included', () async {
      when(() => service.fetchCollectionSummary('s1')).thenAnswer(
        (_) async => [
          {
            'bucket': 'finance_authority',
            'label_ar': 'شؤون مالية',
            'counts_as_collected': true,
            'receipt_count': 2,
            'bucket_total': '230.00',
          },
          {
            'bucket': 'correction',
            'label_ar': 'تسويات',
            'counts_as_collected': false,
            'receipt_count': 0,
            'bucket_total': '0',
          },
        ],
      );

      final buckets = (await repo.collectionSummary('s1')).getOrElse((_) => []);

      expect(buckets, const [
        CollectionBucketTotal(
          bucket: 'finance_authority',
          labelAr: 'شؤون مالية',
          countsAsCollected: true,
          receiptCount: 2,
          bucketTotal: '230.00',
        ),
        CollectionBucketTotal(
          bucket: 'correction',
          labelAr: 'تسويات',
          countsAsCollected: false,
          receiptCount: 0,
          bucketTotal: '0',
        ),
      ]);
    });
  });

  group('buckets', () {
    test('maps the reference rows in their display order', () async {
      when(service.fetchBuckets).thenAnswer(
        (_) async => [
          {
            'code': 'finance_authority',
            'label_ar': 'شؤون مالية',
            'counts_as_collected': true,
            'sort_order': 1,
          },
          {
            'code': 'surplus',
            'label_ar': 'فائض عام',
            'counts_as_collected': false,
            'sort_order': 6,
          },
        ],
      );

      final buckets = (await repo.buckets()).getOrElse((_) => []);

      expect(buckets, const [
        CollectionBucket(
          code: 'finance_authority',
          labelAr: 'شؤون مالية',
          countsAsCollected: true,
          sortOrder: 1,
        ),
        CollectionBucket(
          code: 'surplus',
          labelAr: 'فائض عام',
          countsAsCollected: false,
          sortOrder: 6,
        ),
      ]);
    });
  });

  group('openingBalance', () {
    test('returns null when no history has been loaded for the site', () async {
      when(() => service.fetchOpeningBalance('s2')).thenAnswer((_) async => null);

      final result = await repo.openingBalance('s2');

      expect(result.getOrElse((_) => throw StateError('failed')), isNull);
    });

    test('maps the stored row', () async {
      when(() => service.fetchOpeningBalance('s1')).thenAnswer(
        (_) async => {
          'site_id': 's1',
          'cutoff_date': '2025-01-30',
          'works_to_cutoff': '1000.00',
          'settled_first': '400.00',
          'settled_second': '100.00',
          'source_note': 'من شيت الجودة',
        },
      );

      final balance = (await repo.openingBalance('s1')).getOrElse((_) => null);

      expect(
        balance,
        SiteOpeningBalance(
          siteId: 's1',
          cutoffDate: DateTime.utc(2025, 1, 30),
          worksToCutoff: '1000.00',
          settledFirst: '400.00',
          settledSecond: '100.00',
          sourceNote: 'من شيت الجودة',
        ),
      );
    });
  });

  group('collections', () {
    test('maps receipts, a returned one keeping its negative sign', () async {
      when(() => service.fetchCollections('s1')).thenAnswer(
        (_) async => [
          {
            'id': 'r1',
            'site_id': 's1',
            'bucket': 'finance_authority',
            'amount': '-20.00',
            'collected_on': '2025-04-20',
            'reference': 'R-A4',
            'notes': null,
          },
        ],
      );

      final receipts = (await repo.collections('s1')).getOrElse((_) => []);

      expect(receipts, [
        SiteCollection(
          id: 'r1',
          siteId: 's1',
          bucket: 'finance_authority',
          amount: '-20.00',
          collectedOn: DateTime.utc(2025, 4, 20),
          reference: 'R-A4',
        ),
      ]);
    });

    test('a soft delete passes the reason through', () async {
      when(
        () => service.deleteCollection('r1', 'إيصال مكرر'),
      ).thenAnswer((_) async => const <String, dynamic>{});

      final result = await repo.deleteCollection('r1', reason: 'إيصال مكرر');

      expect(result.isRight(), isTrue);
      verify(() => service.deleteCollection('r1', 'إيصال مكرر')).called(1);
    });

    test('the figure the site declared arrives as exact text', () async {
      when(() => service.fetchCollections('s1')).thenAnswer(
        (_) async => [
          {
            'id': 'r2',
            'site_id': 's1',
            'bucket': 'finance_authority',
            'amount': '500.00',
            'collected_on': '2026-11-20',
            'reference': 'R-9',
            'notes': null,
            'declared_collected_total': '98000.50',
          },
        ],
      );

      final receipts = (await repo.collections('s1')).getOrElse((_) => []);

      expect(receipts.single.declaredCollectedTotal, '98000.50');
    });

    test('a receipt that declared nothing carries null', () async {
      when(() => service.fetchCollections('s1')).thenAnswer(
        (_) async => [
          {
            'id': 'r3',
            'site_id': 's1',
            'bucket': 'finance_authority',
            'amount': '500.00',
            'collected_on': '2026-11-20',
            'reference': null,
            'notes': null,
            'declared_collected_total': null,
          },
        ],
      );

      final receipts = (await repo.collections('s1')).getOrElse((_) => []);

      expect(receipts.single.declaredCollectedTotal, isNull);
    });

    test('addCollection posts the declared figure when the site gave one', () async {
      when(() => service.insertCollection(any())).thenAnswer(
        (_) async => {
          'id': 'r4',
          'site_id': 's1',
          'bucket': 'finance_authority',
          'amount': '500.00',
          'collected_on': '2026-11-20',
          'reference': null,
          'notes': null,
          'declared_collected_total': '98000.50',
        },
      );

      await repo.addCollection(
        SiteCollection(
          id: '',
          siteId: 's1',
          bucket: 'finance_authority',
          amount: '500.00',
          collectedOn: DateTime.utc(2026, 11, 20),
          declaredCollectedTotal: '98000.50',
        ),
      );

      final values =
          verify(() => service.insertCollection(captureAny())).captured.single
              as Map<String, dynamic>;
      expect(values['declared_collected_total'], '98000.50');
    });

    test('addCollection omits the key entirely when nothing was declared', () async {
      when(() => service.insertCollection(any())).thenAnswer(
        (_) async => {
          'id': 'r5',
          'site_id': 's1',
          'bucket': 'finance_authority',
          'amount': '500.00',
          'collected_on': '2026-11-20',
          'reference': null,
          'notes': null,
          'declared_collected_total': null,
        },
      );

      await repo.addCollection(
        SiteCollection(
          id: '',
          siteId: 's1',
          bucket: 'finance_authority',
          amount: '500.00',
          collectedOn: DateTime.utc(2026, 11, 20),
        ),
      );

      final values =
          verify(() => service.insertCollection(captureAny())).captured.single
              as Map<String, dynamic>;
      expect(values.containsKey('declared_collected_total'), isFalse);
    });
  });

  group('collection attachments', () {
    test('the letters of a receipt map to entities', () async {
      when(
        () => service.fetchCollectionAttachments('r1'),
      ).thenAnswer((_) async => [attRow]);

      final letters = (await repo.collectionAttachments(
        'r1',
      )).getOrElse((_) => []);

      expect(letters, [
        CollectionAttachment(
          id: 'a1',
          collectionId: 'r1',
          storagePath: 's1/2026/11/2/a1.pdf',
          fileName: 'letter.pdf',
          mime: 'application/pdf',
          sizeBytes: 3,
          sha256: sha,
          uploadedAt: DateTime.utc(2026, 11, 21, 9),
        ),
      ]);
    });

    test('the file reaches the bucket before the row reaches the table', () async {
      when(
        () => service.uploadFile(any(), any(), any()),
      ).thenAnswer((_) async {});
      when(
        () => service.insertCollectionAttachment(any()),
      ).thenAnswer((_) async => attRow);

      final result = await repo.uploadCollectionAttachment(
        collectionId: 'r1',
        storagePath: 's1/2026/11/2/a1.pdf',
        bytes: const [1, 2, 3],
        fileName: 'letter.pdf',
        mime: 'application/pdf',
        sha256Hex: sha,
      );

      expect(result.isRight(), isTrue);
      // One verification pass, not two: verifyInOrder marks the calls it
      // matched as verified, so a later verify() of the same insert finds
      // nothing left. Capturing inside the ordered pass also says the thing
      // worth saying -- the row asserted on here is the one that followed the
      // upload.
      final calls = verifyInOrder([
        () => service.uploadFile(
          's1/2026/11/2/a1.pdf',
          any(),
          'application/pdf',
        ),
        () => service.insertCollectionAttachment(captureAny()),
      ]);

      final values = calls[1].captured.single as Map<String, dynamic>;
      expect(values['size_bytes'], 3);
      expect(values.containsKey('uploaded_by'), isFalse);
    });

    test('a failed upload leaves no row behind', () async {
      when(
        () => service.uploadFile(any(), any(), any()),
      ).thenThrow(const StorageException('upload failed', statusCode: '500'));

      final result = await repo.uploadCollectionAttachment(
        collectionId: 'r1',
        storagePath: 's1/2026/11/2/a1.pdf',
        bytes: const [1, 2, 3],
        fileName: 'letter.pdf',
        mime: 'application/pdf',
        sha256Hex: sha,
      );

      expect(result.isLeft(), isTrue);
      verifyNever(() => service.insertCollectionAttachment(any()));
    });

    test('a byte-identical letter comes back as a duplicate', () async {
      when(
        () => service.uploadFile(any(), any(), any()),
      ).thenAnswer((_) async {});
      when(() => service.insertCollectionAttachment(any())).thenThrow(
        const PostgrestException(
          message:
              'duplicate key value violates unique constraint '
              '"collection_attachments_active_sha256"',
          code: '23505',
        ),
      );

      final result = await repo.uploadCollectionAttachment(
        collectionId: 'r1',
        storagePath: 's1/2026/11/2/a1.pdf',
        bytes: const [1, 2, 3],
        fileName: 'letter.pdf',
        mime: 'application/pdf',
        sha256Hex: sha,
      );

      expect(result.getLeft().toNullable(), isA<DuplicateFailure>());
    });

    test('a letter is read through a short lived signed url', () async {
      when(
        () => service.signedUrl('s1/2026/11/2/a1.pdf'),
      ).thenAnswer((_) async => 'https://example.test/signed');

      final result = await repo.collectionAttachmentUrl(
        CollectionAttachment(
          id: 'a1',
          collectionId: 'r1',
          storagePath: 's1/2026/11/2/a1.pdf',
          fileName: 'letter.pdf',
          mime: 'application/pdf',
          sizeBytes: 3,
          sha256: sha,
          uploadedAt: DateTime.utc(2026, 11, 21, 9),
        ),
      );

      expect(result.getOrElse((_) => ''), 'https://example.test/signed');
      verify(() => service.signedUrl('s1/2026/11/2/a1.pdf')).called(1);
    });
  });

  group('recordSiteCollection', () {
    // What public.record_site_collection returns: the new receipt, money as
    // text, the bucket the function chose rather than one the site named.
    const recordedRow = {
      'id': 'r9',
      'site_id': 's1',
      'bucket': 'finance_authority',
      'amount': '2500.00',
      'collected_on': '2026-11-20',
      'reference': 'L-17',
      'notes': null,
      'declared_collected_total': '90000.00',
    };

    Future<Result<SiteCollection>> record({String? declared = '90000.00'}) =>
        repo.recordSiteCollection(
          siteId: 's1',
          collectedOn: DateTime.utc(2026, 11, 20),
          amount: '2500.00',
          reference: 'L-17',
          declaredCollectedTotal: declared,
          storagePath: 's1/2026/11/2/n1.pdf',
          bytes: const [1, 2, 3],
          fileName: 'letter.pdf',
          mime: 'application/pdf',
          sha256Hex: sha,
        );

    test('uploads the letter, then records receipt and letter in one call', () async {
      when(() => service.uploadFile(any(), any(), any())).thenAnswer((_) async {});
      when(() => service.recordSiteCollection(any())).thenAnswer((_) async => recordedRow);

      final result = await record();

      expect(
        result.getRight().toNullable(),
        SiteCollection(
          id: 'r9',
          siteId: 's1',
          bucket: 'finance_authority',
          amount: '2500.00',
          collectedOn: DateTime.utc(2026, 11, 20),
          reference: 'L-17',
          declaredCollectedTotal: '90000.00',
        ),
      );
      final calls = verifyInOrder([
        () => service.uploadFile('s1/2026/11/2/n1.pdf', any(), 'application/pdf'),
        () => service.recordSiteCollection(captureAny()),
      ]);
      expect(calls[1].captured.single, {
        'p_site_id': 's1',
        'p_collected_on': '2026-11-20',
        'p_amount': '2500.00',
        'p_reference': 'L-17',
        'p_declared_collected_total': '90000.00',
        'p_storage_path': 's1/2026/11/2/n1.pdf',
        'p_file_name': 'letter.pdf',
        'p_mime': 'application/pdf',
        'p_size_bytes': 3,
        'p_sha256': sha,
      });
    });

    test('the site never names the bucket', () async {
      when(() => service.uploadFile(any(), any(), any())).thenAnswer((_) async {});
      when(() => service.recordSiteCollection(any())).thenAnswer((_) async => recordedRow);

      await record(declared: null);

      final params =
          verify(() => service.recordSiteCollection(captureAny())).captured.single
              as Map<String, dynamic>;
      expect(params.keys.where((key) => key.contains('bucket')), isEmpty);
      expect(params['p_declared_collected_total'], isNull);
    });

    test('a failed upload records nothing', () async {
      when(
        () => service.uploadFile(any(), any(), any()),
      ).thenThrow(const StorageException('upload failed', statusCode: '500'));

      final result = await record();

      expect(result.isLeft(), isTrue);
      verifyNever(() => service.recordSiteCollection(any()));
    });

    test('a byte-identical letter comes back as a duplicate', () async {
      when(() => service.uploadFile(any(), any(), any())).thenAnswer((_) async {});
      when(() => service.recordSiteCollection(any())).thenThrow(
        const PostgrestException(
          message:
              'duplicate key value violates unique constraint '
              '"collection_attachments_active_sha256"',
          code: '23505',
        ),
      );

      final result = await record();

      expect(result.getLeft().toNullable(), isA<DuplicateFailure>());
    });
  });
}
