import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gawda_app/core/error/app_failure.dart';
import 'package:gawda_app/features/cumulative/domain/entities/collection_bucket.dart';
import 'package:gawda_app/features/cumulative/domain/entities/site_collection.dart';
import 'package:gawda_app/features/cumulative/domain/entities/site_cumulative_total.dart';
import 'package:gawda_app/features/cumulative/domain/entities/site_opening_balance.dart';
import 'package:gawda_app/features/cumulative/domain/repositories/cumulative_repository.dart';
import 'package:gawda_app/features/cumulative/presentation/bloc/site_finance_cubit.dart';
import 'package:mocktail/mocktail.dart';

class MockCumulativeRepository extends Mock implements CumulativeRepository {}

const _siteId = 'site-1';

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

const _reloadedTotals = SiteCumulativeTotal(
  siteId: _siteId,
  siteCode: 'A-01',
  siteName: 'موقع أول',
  openingSettled: '900.00',
  openingUnsettled: '0.00',
  testsSinceCutoff: '500.00',
  testsPending: '45.00',
  collectedSinceCutoff: '400.00',
  testsTotal: '1500.00',
  collectedTotal: '1300.00',
  remaining: '200.00',
  testsTotalInclusive: '1500.00',
  remainingInclusive: '200.00',
);

final _opening = SiteOpeningBalance(
  siteId: _siteId,
  cutoffDate: DateTime.utc(2024, 12, 31),
  worksToCutoff: '1000.00',
  settledFirst: '600.00',
  settledSecond: '300.00',
  sourceNote: 'الشيت',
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
  SiteCollection(
    id: 'col-2',
    siteId: _siteId,
    bucket: 'surplus',
    amount: '-50.00',
    collectedOn: DateTime.utc(2025, 4, 1),
  ),
];

void main() {
  late MockCumulativeRepository repo;

  setUpAll(() {
    registerFallbackValue(_opening);
    registerFallbackValue(_collections.first);
  });

  setUp(() {
    repo = MockCumulativeRepository();
  });

  void stubReads({List<SiteCumulativeTotal>? totals}) {
    when(
      () => repo.siteTotals(siteId: _siteId),
    ).thenAnswer((_) async => Right(totals ?? const [_totals]));
    when(() => repo.openingBalance(_siteId)).thenAnswer((_) async => Right(_opening));
    when(() => repo.buckets()).thenAnswer((_) async => const Right(_buckets));
    when(() => repo.collections(_siteId)).thenAnswer((_) async => Right(_collections));
  }

  group('SiteFinanceCubit', () {
    test('starts in the initial state', () {
      expect(SiteFinanceCubit(repo).state, isA<SiteFinanceInitial>());
    });

    blocTest<SiteFinanceCubit, SiteFinanceState>(
      'load() reads the totals, the opening balance, the buckets and the receipts',
      build: () {
        stubReads();
        return SiteFinanceCubit(repo);
      },
      act: (cubit) => cubit.load(_siteId),
      expect: () => [isA<SiteFinanceLoading>(), isA<SiteFinanceLoaded>()],
      verify: (cubit) {
        final state = cubit.state as SiteFinanceLoaded;
        expect(state.siteId, _siteId);
        expect(state.totals, _totals);
        expect(state.opening, _opening);
        expect(state.buckets, _buckets);
        expect(state.collections, _collections);
        expect(state.actionFailure, isNull);
      },
    );

    blocTest<SiteFinanceCubit, SiteFinanceState>(
      'a site with no opening balance yet loads with a null opening',
      build: () {
        stubReads(totals: const []);
        when(
          () => repo.openingBalance(_siteId),
        ).thenAnswer((_) async => const Right<AppFailure, SiteOpeningBalance?>(null));
        return SiteFinanceCubit(repo);
      },
      act: (cubit) => cubit.load(_siteId),
      verify: (cubit) {
        final state = cubit.state as SiteFinanceLoaded;
        expect(state.opening, isNull);
        expect(state.totals, isNull);
      },
    );

    blocTest<SiteFinanceCubit, SiteFinanceState>(
      'a failing read emits the failure',
      build: () {
        stubReads();
        when(() => repo.collections(_siteId)).thenAnswer((_) async => const Left(NetworkFailure()));
        return SiteFinanceCubit(repo);
      },
      act: (cubit) => cubit.load(_siteId),
      expect: () => [isA<SiteFinanceLoading>(), isA<SiteFinanceFailed>()],
      verify: (cubit) {
        expect((cubit.state as SiteFinanceFailed).failure, isA<NetworkFailure>());
      },
    );

    blocTest<SiteFinanceCubit, SiteFinanceState>(
      'saveOpening() reloads the totals on success',
      build: () {
        stubReads();
        var reads = 0;
        when(() => repo.siteTotals(siteId: _siteId)).thenAnswer((_) async {
          reads += 1;
          return Right(reads == 1 ? const [_totals] : const [_reloadedTotals]);
        });
        when(() => repo.saveOpeningBalance(any())).thenAnswer((_) async => Right(_opening));
        return SiteFinanceCubit(repo);
      },
      act: (cubit) async {
        await cubit.load(_siteId);
        await cubit.saveOpening(_opening);
      },
      verify: (cubit) {
        final state = cubit.state as SiteFinanceLoaded;
        expect(state.totals, _reloadedTotals);
        expect(state.actionFailure, isNull);
        verify(() => repo.saveOpeningBalance(_opening)).called(1);
        verify(() => repo.siteTotals(siteId: _siteId)).called(2);
      },
    );

    blocTest<SiteFinanceCubit, SiteFinanceState>(
      'saveOpening() emits the failure unchanged and keeps the receipts on screen',
      build: () {
        stubReads();
        when(
          () => repo.saveOpeningBalance(any()),
        ).thenAnswer((_) async => const Left(ForbiddenFailure()));
        return SiteFinanceCubit(repo);
      },
      act: (cubit) async {
        await cubit.load(_siteId);
        await cubit.saveOpening(_opening);
      },
      verify: (cubit) {
        final state = cubit.state as SiteFinanceLoaded;
        expect(state.actionFailure, isA<ForbiddenFailure>());
        expect(state.collections, _collections);
      },
    );

    blocTest<SiteFinanceCubit, SiteFinanceState>(
      'addCollection() with a zero amount never reaches the repository',
      build: () {
        stubReads();
        when(() => repo.addCollection(any())).thenAnswer((_) async => Right(_collections.first));
        return SiteFinanceCubit(repo);
      },
      act: (cubit) async {
        await cubit.load(_siteId);
        await cubit.addCollection(
          SiteCollection(
            id: '',
            siteId: _siteId,
            bucket: 'budget_1',
            amount: '0.00',
            collectedOn: DateTime.utc(2025, 5, 1),
          ),
        );
      },
      verify: (cubit) {
        final state = cubit.state as SiteFinanceLoaded;
        expect(state.actionFailure, const BusinessRuleFailure('amount_zero'));
        expect(state.collections, _collections);
        verifyNever(() => repo.addCollection(any()));
      },
    );

    blocTest<SiteFinanceCubit, SiteFinanceState>(
      'addCollection() adds the saved receipt and reloads the totals',
      build: () {
        stubReads();
        var reads = 0;
        when(() => repo.siteTotals(siteId: _siteId)).thenAnswer((_) async {
          reads += 1;
          return Right(reads == 1 ? const [_totals] : const [_reloadedTotals]);
        });
        when(() => repo.addCollection(any())).thenAnswer(
          (invocation) async => Right(
            (invocation.positionalArguments.first as SiteCollection).copyWith(id: 'col-3'),
          ),
        );
        return SiteFinanceCubit(repo);
      },
      act: (cubit) async {
        await cubit.load(_siteId);
        await cubit.addCollection(
          SiteCollection(
            id: '',
            siteId: _siteId,
            bucket: 'budget_1',
            amount: '250.00',
            collectedOn: DateTime.utc(2025, 5, 1),
          ),
        );
      },
      verify: (cubit) {
        final state = cubit.state as SiteFinanceLoaded;
        expect(
          state.collections.map((c) => c.id),
          containsAll(<String>['col-1', 'col-2', 'col-3']),
        );
        expect(state.totals, _reloadedTotals);
        expect(state.actionFailure, isNull);
      },
    );

    blocTest<SiteFinanceCubit, SiteFinanceState>(
      'deleteCollection() removes the row from the loaded state',
      build: () {
        stubReads();
        when(
          () => repo.deleteCollection('col-1', reason: any(named: 'reason')),
        ).thenAnswer((_) async => const Right(null));
        return SiteFinanceCubit(repo);
      },
      act: (cubit) async {
        await cubit.load(_siteId);
        await cubit.deleteCollection('col-1', 'سند ملغي');
      },
      verify: (cubit) {
        final state = cubit.state as SiteFinanceLoaded;
        expect(state.collections.map((c) => c.id), ['col-2']);
        verify(() => repo.deleteCollection('col-1', reason: 'سند ملغي')).called(1);
      },
    );

    blocTest<SiteFinanceCubit, SiteFinanceState>(
      'a failing delete keeps the row and surfaces the failure',
      build: () {
        stubReads();
        when(
          () => repo.deleteCollection('col-1', reason: any(named: 'reason')),
        ).thenAnswer((_) async => const Left(ForbiddenFailure()));
        return SiteFinanceCubit(repo);
      },
      act: (cubit) async {
        await cubit.load(_siteId);
        await cubit.deleteCollection('col-1', null);
      },
      verify: (cubit) {
        final state = cubit.state as SiteFinanceLoaded;
        expect(state.collections, _collections);
        expect(state.actionFailure, isA<ForbiddenFailure>());
      },
    );
  });
}
