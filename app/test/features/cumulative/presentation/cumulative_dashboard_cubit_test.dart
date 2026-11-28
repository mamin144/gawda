import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gawda_app/core/error/app_failure.dart';
import 'package:gawda_app/features/cumulative/domain/entities/quality_grand_total.dart';
import 'package:gawda_app/features/cumulative/domain/entities/site_cumulative_total.dart';
import 'package:gawda_app/features/cumulative/domain/repositories/cumulative_repository.dart';
import 'package:gawda_app/features/cumulative/presentation/bloc/cumulative_dashboard_cubit.dart';
import 'package:mocktail/mocktail.dart';

class MockCumulativeRepository extends Mock implements CumulativeRepository {}

const _grandTotal = QualityGrandTotal(
  siteCount: 2,
  testsTotal: '1310.00',
  collectedTotal: '1000.00',
  remaining: '310.00',
  testsPending: '45.00',
  testsTotalInclusive: '1310.00',
  remainingInclusive: '310.00',
);

const _rows = [
  SiteCumulativeTotal(
    siteId: 'site-1',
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
  ),
  SiteCumulativeTotal(
    siteId: 'site-2',
    siteCode: 'A-02',
    siteName: 'موقع ثان',
    openingSettled: '0.00',
    openingUnsettled: '0.00',
    testsSinceCutoff: '510.00',
    testsPending: '0.00',
    collectedSinceCutoff: '400.00',
    testsTotal: '510.00',
    collectedTotal: '400.00',
    remaining: '110.00',
    testsTotalInclusive: '510.00',
    remainingInclusive: '110.00',
  ),
];

void main() {
  late MockCumulativeRepository repo;

  setUp(() {
    repo = MockCumulativeRepository();
  });

  void stubSuccess() {
    when(() => repo.grandTotal()).thenAnswer((_) async => const Right(_grandTotal));
    when(() => repo.siteTotals()).thenAnswer((_) async => const Right(_rows));
  }

  group('CumulativeDashboardCubit', () {
    test('starts in the initial state', () {
      expect(CumulativeDashboardCubit(repo).state, isA<CumulativeInitial>());
    });

    blocTest<CumulativeDashboardCubit, CumulativeState>(
      'load() emits loading then loaded with the grand total and the rows',
      build: () {
        stubSuccess();
        return CumulativeDashboardCubit(repo);
      },
      act: (cubit) => cubit.load(),
      expect: () => [isA<CumulativeLoading>(), isA<CumulativeLoaded>()],
      verify: (cubit) {
        final state = cubit.state as CumulativeLoaded;
        expect(state.grandTotal, _grandTotal);
        expect(state.rows, _rows);
        verify(() => repo.grandTotal()).called(1);
        verify(() => repo.siteTotals()).called(1);
      },
    );

    blocTest<CumulativeDashboardCubit, CumulativeState>(
      'a failing grand total emits the failure',
      build: () {
        when(
          () => repo.grandTotal(),
        ).thenAnswer((_) async => const Left(ForbiddenFailure()));
        when(() => repo.siteTotals()).thenAnswer((_) async => const Right(_rows));
        return CumulativeDashboardCubit(repo);
      },
      act: (cubit) => cubit.load(),
      expect: () => [isA<CumulativeLoading>(), isA<CumulativeFailed>()],
      verify: (cubit) {
        expect((cubit.state as CumulativeFailed).failure, isA<ForbiddenFailure>());
      },
    );

    blocTest<CumulativeDashboardCubit, CumulativeState>(
      'a failing site totals read emits the failure',
      build: () {
        when(() => repo.grandTotal()).thenAnswer((_) async => const Right(_grandTotal));
        when(
          () => repo.siteTotals(),
        ).thenAnswer((_) async => const Left(NetworkFailure()));
        return CumulativeDashboardCubit(repo);
      },
      act: (cubit) => cubit.load(),
      expect: () => [isA<CumulativeLoading>(), isA<CumulativeFailed>()],
      verify: (cubit) {
        expect((cubit.state as CumulativeFailed).failure, isA<NetworkFailure>());
      },
    );

    blocTest<CumulativeDashboardCubit, CumulativeState>(
      'refresh() re-reads both figures without clearing the screen',
      build: () {
        var reads = 0;
        when(() => repo.grandTotal()).thenAnswer((_) async => const Right(_grandTotal));
        when(() => repo.siteTotals()).thenAnswer((_) async {
          reads += 1;
          return Right(reads == 1 ? _rows : _rows.take(1).toList());
        });
        return CumulativeDashboardCubit(repo);
      },
      act: (cubit) async {
        await cubit.load();
        await cubit.refresh();
      },
      expect: () => [isA<CumulativeLoading>(), isA<CumulativeLoaded>(), isA<CumulativeLoaded>()],
      verify: (_) {
        verify(() => repo.grandTotal()).called(2);
        verify(() => repo.siteTotals()).called(2);
      },
    );
  });
}
