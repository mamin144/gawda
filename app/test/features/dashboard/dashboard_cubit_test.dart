import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gawda_app/core/error/app_failure.dart';
import 'package:gawda_app/core/error/result.dart';
import 'package:gawda_app/features/certificates/domain/certificate_periods.dart';
import 'package:gawda_app/features/certificates/domain/entities/certificate.dart';
import 'package:gawda_app/features/certificates/domain/entities/certificate_status.dart';
import 'package:gawda_app/features/certificates/domain/repositories/certificates_repository.dart';
import 'package:gawda_app/features/dashboard/domain/entities/dashboard_totals.dart';
import 'package:gawda_app/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:gawda_app/features/dashboard/presentation/bloc/dashboard_cubit.dart';
import 'package:gawda_app/features/sites/domain/entities/site.dart';
import 'package:gawda_app/features/sites/domain/repositories/sites_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockDashboardRepository extends Mock implements DashboardRepository {}

class MockSitesRepository extends Mock implements SitesRepository {}

class MockCertificatesRepository extends Mock implements CertificatesRepository {}

const _nov1 = PeriodRef(year: 2026, month: 11, half: 1);
const _oct2 = PeriodRef(year: 2026, month: 10, half: 2);
const _site = Site(id: 's1', code: 'A01', name: 'برج الشمال', isActive: true);
const _counts = [StatusCount(status: CertificateStatus.inReview, count: 2)];

Certificate _cert(String id, CertificateStatus status) => Certificate(
  id: id,
  siteId: 's1',
  certificateDate: DateTime(2026, 11, 1),
  periodYear: 2026,
  periodMonth: 11,
  periodHalf: 1,
  amount: '100',
  status: status,
  createdBy: 'u1',
  createdAt: DateTime.utc(2026, 11, 1),
  updatedAt: DateTime.utc(2026, 11, 1),
);

void main() {
  late MockDashboardRepository dashboard;
  late MockSitesRepository sites;
  late MockCertificatesRepository certs;

  setUpAll(() {
    registerFallbackValue(_nov1);
    registerFallbackValue(CertificateStatus.draft);
  });

  void stubAll() {
    when(
      () => dashboard.statusCounts(any(), siteId: any(named: 'siteId')),
    ).thenAnswer((_) async => const Right(_counts));
    when(
      () => dashboard.sitePeriodTotals(any(), siteId: any(named: 'siteId')),
    ).thenAnswer((_) async => const Right([]));
    when(() => dashboard.periodLateness(any())).thenAnswer((_) async => const Right([]));
    when(() => sites.list()).thenAnswer((_) async => const Right([_site]));
    when(
      () => certs.listAll(
        siteIds: any(named: 'siteIds'),
        year: any(named: 'year'),
        month: any(named: 'month'),
        half: any(named: 'half'),
        status: any(named: 'status'),
      ),
    ).thenAnswer((invocation) async {
      final status = invocation.namedArguments[#status] as CertificateStatus;
      return Right([_cert('c-${status.toDb()}', status)]);
    });
  }

  setUp(() {
    dashboard = MockDashboardRepository();
    sites = MockSitesRepository();
    certs = MockCertificatesRepository();
    stubAll();
  });

  DashboardCubit build({DateTime? now}) =>
      DashboardCubit(dashboard, sites, certs, now: () => now ?? DateTime(2026, 11, 20));

  blocTest<DashboardCubit, DashboardState>(
    'opens on the period that most recently fell due, with every list',
    build: build,
    act: (cubit) => cubit.load(),
    expect: () => [
      const DashboardLoading(),
      DashboardLoaded(
        sites: const [_site],
        period: _nov1,
        siteId: null,
        statusCounts: _counts,
        totals: const [],
        late: const [],
        inReview: [_cert('c-in_review', CertificateStatus.inReview)],
        returned: [_cert('c-returned', CertificateStatus.returned)],
      ),
    ],
    verify: (_) {
      verify(() => dashboard.statusCounts(_nov1, siteId: null)).called(1);
      verify(() => dashboard.periodLateness(_nov1)).called(1);
      verify(
        () => certs.listAll(year: 2026, month: 11, half: 1, status: CertificateStatus.inReview),
      ).called(1);
    },
  );

  blocTest<DashboardCubit, DashboardState>(
    'before the 18th it opens on the second half of last month',
    build: () => build(now: DateTime(2026, 11, 10)),
    act: (cubit) => cubit.load(),
    verify: (cubit) => expect((cubit.state as DashboardLoaded).period, _oct2),
  );

  blocTest<DashboardCubit, DashboardState>(
    'a site filter reaches the site-aware reads, not the lateness read',
    build: build,
    act: (cubit) async {
      await cubit.load();
      await cubit.setSite('s1');
    },
    verify: (cubit) {
      expect((cubit.state as DashboardLoaded).siteId, 's1');
      verify(() => dashboard.statusCounts(_nov1, siteId: 's1')).called(1);
      verify(() => dashboard.sitePeriodTotals(_nov1, siteId: 's1')).called(1);
      verify(
        () => certs.listAll(
          siteIds: ['s1'],
          year: 2026,
          month: 11,
          half: 1,
          status: CertificateStatus.returned,
        ),
      ).called(1);
      verify(() => dashboard.periodLateness(_nov1)).called(2);
    },
  );

  blocTest<DashboardCubit, DashboardState>(
    'a new period re-reads everything for it',
    build: build,
    act: (cubit) async {
      await cubit.load();
      await cubit.setPeriod(_oct2);
    },
    verify: (cubit) {
      expect((cubit.state as DashboardLoaded).period, _oct2);
      verify(() => dashboard.periodLateness(_oct2)).called(1);
    },
  );

  blocTest<DashboardCubit, DashboardState>(
    'one failed read reports one error',
    setUp: () => when(
      () => dashboard.periodLateness(any()),
    ).thenAnswer((_) async => const Left(NetworkFailure())),
    build: build,
    act: (cubit) => cubit.load(),
    expect: () => [const DashboardLoading(), const DashboardError(NetworkFailure())],
  );

  test('a slow answer for an old filter never replaces a newer one', () async {
    final slow = Completer<Result<List<PeriodLateness>>>();
    when(() => dashboard.periodLateness(_nov1)).thenAnswer((_) => slow.future);
    final cubit = build();
    addTearDown(cubit.close);

    final first = cubit.load();
    await cubit.setPeriod(_oct2);
    slow.complete(const Right([]));
    await first;

    expect((cubit.state as DashboardLoaded).period, _oct2);
  });
}
