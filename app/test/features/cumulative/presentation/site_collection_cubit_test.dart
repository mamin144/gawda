import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gawda_app/core/error/app_failure.dart';
import 'package:gawda_app/features/cumulative/domain/entities/collection_bucket.dart';
import 'package:gawda_app/features/cumulative/domain/entities/site_collection.dart';
import 'package:gawda_app/features/cumulative/domain/entities/site_cumulative_total.dart';
import 'package:gawda_app/features/cumulative/domain/repositories/cumulative_repository.dart';
import 'package:gawda_app/features/cumulative/presentation/bloc/site_collection_cubit.dart';
import 'package:mocktail/mocktail.dart';

class MockCumulativeRepository extends Mock implements CumulativeRepository {}

const _buckets = [
  CollectionBucket(
    code: 'finance_authority',
    labelAr: 'شؤون مالية',
    countsAsCollected: true,
    sortOrder: 1,
  ),
];

SiteCumulativeTotal _total(String siteId, String collected) => SiteCumulativeTotal(
  siteId: siteId,
  siteCode: 'C-$siteId',
  siteName: 'موقع $siteId',
  openingSettled: '0.00',
  openingUnsettled: '0.00',
  testsSinceCutoff: '0.00',
  testsPending: '0.00',
  collectedSinceCutoff: collected,
  testsTotal: '1000.00',
  collectedTotal: collected,
  remaining: '0.00',
  testsTotalInclusive: '1000.00',
  remainingInclusive: '0.00',
);

final _s1 = _total('s1', '600.00');
final _s1After = _total('s1', '3100.00');
final _s2 = _total('s2', '50.00');

final _recorded = SiteCollection(
  id: 'r9',
  siteId: 's1',
  bucket: 'finance_authority',
  amount: '2500.00',
  collectedOn: DateTime(2026, 11, 20),
);

void main() {
  late MockCumulativeRepository repo;

  setUp(() {
    repo = MockCumulativeRepository();
    when(() => repo.buckets()).thenAnswer((_) async => const Right(_buckets));
  });

  SiteCollectionCubit build() => SiteCollectionCubit(repo, newId: () => 'n1');

  Future<bool> record(SiteCollectionCubit cubit) => cubit.record(
    collectedOn: DateTime(2026, 11, 20),
    amount: '2500.00',
    reference: 'L-17',
    declaredCollectedTotal: '90000.00',
    bytes: const [1, 2, 3],
    fileName: 'Letter.PDF',
    mime: 'application/pdf',
    sha256Hex: 'abc',
  );

  group('load', () {
    blocTest<SiteCollectionCubit, SiteCollectionState>(
      'reads the visible sites through RLS and opens the first',
      setUp: () => when(() => repo.siteTotals()).thenAnswer((_) async => Right([_s1, _s2])),
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [
        const SiteCollectionLoading(),
        SiteCollectionLoaded(siteId: 's1', buckets: _buckets, totals: _s1, sites: [_s1, _s2]),
      ],
      verify: (_) => verify(() => repo.siteTotals()).called(1),
    );

    blocTest<SiteCollectionCubit, SiteCollectionState>(
      'a user who can see no site gets an error, not an empty form',
      setUp: () => when(() => repo.siteTotals()).thenAnswer((_) async => const Right([])),
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [const SiteCollectionLoading(), const SiteCollectionError(ForbiddenFailure())],
    );

    blocTest<SiteCollectionCubit, SiteCollectionState>(
      'a failed read is reported',
      setUp: () =>
          when(() => repo.siteTotals()).thenAnswer((_) async => const Left(NetworkFailure())),
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [const SiteCollectionLoading(), const SiteCollectionError(NetworkFailure())],
    );
  });

  group('selectSite', () {
    blocTest<SiteCollectionCubit, SiteCollectionState>(
      'a user mapped to two sites can switch to the second',
      setUp: () => when(() => repo.siteTotals()).thenAnswer((_) async => Right([_s1, _s2])),
      build: build,
      act: (cubit) async {
        await cubit.load();
        cubit.selectSite('s2');
      },
      skip: 2,
      expect: () => [
        SiteCollectionLoaded(siteId: 's2', buckets: _buckets, totals: _s2, sites: [_s1, _s2]),
      ],
    );
  });

  group('refreshTotals', () {
    blocTest<SiteCollectionCubit, SiteCollectionState>(
      'rereads the figures without dropping the form to a loading state',
      setUp: () {
        var reads = 0;
        when(() => repo.siteTotals())
            .thenAnswer((_) async => Right(reads++ == 0 ? [_s1] : [_s1After]));
      },
      build: build,
      act: (cubit) async {
        await cubit.load();
        await cubit.refreshTotals();
      },
      skip: 2,
      expect: () => [
        SiteCollectionLoaded(siteId: 's1', buckets: _buckets, totals: _s1After, sites: [_s1After]),
      ],
    );

    blocTest<SiteCollectionCubit, SiteCollectionState>(
      'a failed reread keeps the figures on screen',
      setUp: () {
        var reads = 0;
        when(() => repo.siteTotals()).thenAnswer(
          (_) async => reads++ == 0 ? Right([_s1]) : const Left(NetworkFailure()),
        );
      },
      build: build,
      act: (cubit) async {
        await cubit.load();
        await cubit.refreshTotals();
      },
      skip: 2,
      expect: () => <SiteCollectionState>[],
    );
  });

  group('record', () {
    blocTest<SiteCollectionCubit, SiteCollectionState>(
      'records under the letter date path, then reloads the totals',
      setUp: () {
        var reads = 0;
        when(() => repo.siteTotals())
            .thenAnswer((_) async => Right(reads++ == 0 ? [_s1] : [_s1After]));
        when(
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
        ).thenAnswer((_) async => Right(_recorded));
      },
      build: build,
      act: (cubit) async {
        await cubit.load();
        expect(await record(cubit), isTrue);
      },
      skip: 2,
      expect: () => [
        SiteCollectionLoaded(
          siteId: 's1',
          buckets: _buckets,
          totals: _s1,
          sites: [_s1],
          actionInFlight: true,
        ),
        SiteCollectionLoaded(siteId: 's1', buckets: _buckets, totals: _s1After, sites: [_s1After]),
      ],
      verify: (_) => verify(
        () => repo.recordSiteCollection(
          siteId: 's1',
          collectedOn: DateTime(2026, 11, 20),
          amount: '2500.00',
          reference: 'L-17',
          declaredCollectedTotal: '90000.00',
          // 20 November is the second half: the path the bucket policies read.
          storagePath: 's1/2026/11/2/n1.pdf',
          bytes: const [1, 2, 3],
          fileName: 'Letter.PDF',
          mime: 'application/pdf',
          sha256Hex: 'abc',
        ),
      ).called(1),
    );

    blocTest<SiteCollectionCubit, SiteCollectionState>(
      'a refused record keeps the figures and reports the failure',
      setUp: () {
        when(() => repo.siteTotals()).thenAnswer((_) async => Right([_s1]));
        when(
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
        ).thenAnswer((_) async => const Left(DuplicateFailure()));
      },
      build: build,
      act: (cubit) async {
        await cubit.load();
        expect(await record(cubit), isFalse);
      },
      skip: 3,
      expect: () => [
        SiteCollectionLoaded(
          siteId: 's1',
          buckets: _buckets,
          totals: _s1,
          sites: [_s1],
          actionError: const DuplicateFailure(),
        ),
      ],
      verify: (_) => verify(() => repo.siteTotals()).called(1),
    );
  });
}
