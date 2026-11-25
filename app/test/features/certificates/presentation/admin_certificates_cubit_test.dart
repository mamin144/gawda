import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gawda_app/core/error/app_failure.dart';
import 'package:gawda_app/features/certificates/domain/certificate_periods.dart';
import 'package:gawda_app/features/certificates/domain/entities/certificate.dart';
import 'package:gawda_app/features/certificates/domain/entities/certificate_status.dart';
import 'package:gawda_app/features/certificates/domain/repositories/certificates_repository.dart';
import 'package:gawda_app/features/certificates/presentation/bloc/admin_certificates_cubit.dart';
import 'package:gawda_app/features/sites/domain/entities/site.dart';
import 'package:gawda_app/features/sites/domain/repositories/sites_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockCertificatesRepository extends Mock implements CertificatesRepository {}

class MockSitesRepository extends Mock implements SitesRepository {}

void main() {
  late MockCertificatesRepository certs;
  late MockSitesRepository sites;

  const alpha = Site(id: 's1', code: 'A-1', name: 'برج الشمال', isActive: true);
  const beta = Site(id: 's2', code: 'B-2', name: 'Beta Yard', isActive: true);
  const allSites = [alpha, beta];

  Certificate cert(String id, {String siteId = 's1'}) => Certificate(
    id: id,
    siteId: siteId,
    certificateDate: DateTime.utc(2026, 11, 10),
    periodYear: 2026,
    periodMonth: 11,
    periodHalf: 1,
    amount: '1000.00',
    status: CertificateStatus.inReview,
    createdBy: 'u1',
    submittedAt: DateTime.utc(2026, 11, 11),
    createdAt: DateTime.utc(2026, 11, 10),
    updatedAt: DateTime.utc(2026, 11, 11),
  );

  final c1 = cert('c1');
  final c2 = cert('c2', siteId: 's2');
  final c3 = cert('c3');

  /// Two rows at offset 0 (a full page for `pageSize: 2`), one at offset 2.
  List<Certificate> pageAt(int offset) => switch (offset) {
    0 => [c1, c2],
    2 => [c3],
    _ => const [],
  };

  /// Records the arguments of every `listAll` call, in order.
  late List<Map<Symbol, dynamic>> calls;

  setUpAll(() {
    registerFallbackValue(CertificateSort.newestByDate);
  });

  setUp(() {
    certs = MockCertificatesRepository();
    sites = MockSitesRepository();
    calls = [];
    when(() => sites.list()).thenAnswer((_) async => const Right(allSites));
    when(
      () => certs.listAll(
        siteIds: any(named: 'siteIds'),
        year: any(named: 'year'),
        month: any(named: 'month'),
        half: any(named: 'half'),
        status: any(named: 'status'),
        sort: any(named: 'sort'),
        limit: any(named: 'limit'),
        offset: any(named: 'offset'),
      ),
    ).thenAnswer((invocation) async {
      calls.add(invocation.namedArguments);
      final offset = invocation.namedArguments[const Symbol('offset')] as int;
      return Right(pageAt(offset));
    });
  });

  group('load', () {
    blocTest<AdminCertificatesCubit, AdminCertificatesState>(
      'emits Loading then Loaded with the sites and the first page',
      build: () => AdminCertificatesCubit(certs, sites, pageSize: 2),
      act: (cubit) => cubit.load(),
      expect: () => [
        const AdminCertificatesLoading(),
        AdminCertificatesLoaded(sites: allSites, records: [c1, c2], hasMore: true),
      ],
      verify: (_) {
        expect(calls, hasLength(1));
        expect(calls.single[const Symbol('siteIds')], isNull);
        expect(calls.single[const Symbol('status')], isNull);
        expect(calls.single[const Symbol('sort')], CertificateSort.newestByDate);
        expect(calls.single[const Symbol('limit')], 2);
        expect(calls.single[const Symbol('offset')], 0);
      },
    );

    blocTest<AdminCertificatesCubit, AdminCertificatesState>(
      'passes fixedStatus and the sort order to listAll',
      build: () => AdminCertificatesCubit(
        certs,
        sites,
        sort: CertificateSort.oldestBySubmission,
        fixedStatus: CertificateStatus.inReview,
        pageSize: 2,
      ),
      act: (cubit) => cubit.load(),
      verify: (_) {
        expect(calls.single[const Symbol('status')], CertificateStatus.inReview);
        expect(calls.single[const Symbol('sort')], CertificateSort.oldestBySubmission);
      },
    );

    blocTest<AdminCertificatesCubit, AdminCertificatesState>(
      'hasMore is false when the first page came back short',
      build: () => AdminCertificatesCubit(certs, sites, pageSize: 3),
      act: (cubit) => cubit.load(),
      expect: () => [
        const AdminCertificatesLoading(),
        AdminCertificatesLoaded(sites: allSites, records: [c1, c2]),
      ],
    );

    blocTest<AdminCertificatesCubit, AdminCertificatesState>(
      'emits Error when listAll fails',
      setUp: () => when(
        () => certs.listAll(
          siteIds: any(named: 'siteIds'),
          year: any(named: 'year'),
          month: any(named: 'month'),
          half: any(named: 'half'),
          status: any(named: 'status'),
          sort: any(named: 'sort'),
          limit: any(named: 'limit'),
          offset: any(named: 'offset'),
        ),
      ).thenAnswer((_) async => const Left(NetworkFailure())),
      build: () => AdminCertificatesCubit(certs, sites, pageSize: 2),
      act: (cubit) => cubit.load(),
      expect: () => [
        const AdminCertificatesLoading(),
        const AdminCertificatesError(NetworkFailure()),
      ],
    );

    blocTest<AdminCertificatesCubit, AdminCertificatesState>(
      'emits Error when the sites list fails',
      setUp: () => when(() => sites.list()).thenAnswer((_) async => const Left(ForbiddenFailure())),
      build: () => AdminCertificatesCubit(certs, sites, pageSize: 2),
      act: (cubit) => cubit.load(),
      expect: () => [
        const AdminCertificatesLoading(),
        const AdminCertificatesError(ForbiddenFailure()),
      ],
    );
  });

  group('loadMore', () {
    blocTest<AdminCertificatesCubit, AdminCertificatesState>(
      'appends the next page, does not duplicate, and clears hasMore',
      build: () => AdminCertificatesCubit(certs, sites, pageSize: 2),
      act: (cubit) async {
        await cubit.load();
        await cubit.loadMore();
      },
      skip: 2,
      expect: () => [
        AdminCertificatesLoaded(
          sites: allSites,
          records: [c1, c2],
          hasMore: true,
          loadingMore: true,
        ),
        AdminCertificatesLoaded(sites: allSites, records: [c1, c2, c3]),
      ],
      verify: (_) {
        expect(calls.map((c) => c[const Symbol('offset')]).toList(), [0, 2]);
      },
    );

    blocTest<AdminCertificatesCubit, AdminCertificatesState>(
      'does nothing when there is no further page',
      build: () => AdminCertificatesCubit(certs, sites, pageSize: 3),
      act: (cubit) async {
        await cubit.load();
        await cubit.loadMore();
      },
      skip: 2,
      expect: () => const <AdminCertificatesState>[],
      verify: (_) => expect(calls, hasLength(1)),
    );
  });

  group('filters', () {
    blocTest<AdminCertificatesCubit, AdminCertificatesState>(
      'setSite re-queries with that site and resets the offset',
      build: () => AdminCertificatesCubit(certs, sites, pageSize: 2),
      act: (cubit) async {
        await cubit.load();
        await cubit.loadMore();
        await cubit.setSite('s2');
      },
      skip: 4,
      expect: () => [
        AdminCertificatesLoaded(
          sites: allSites,
          records: [c1, c2],
          siteId: 's2',
          hasMore: true,
        ),
      ],
      verify: (_) {
        expect(calls.last[const Symbol('siteIds')], ['s2']);
        expect(calls.last[const Symbol('offset')], 0);
      },
    );

    blocTest<AdminCertificatesCubit, AdminCertificatesState>(
      'setPeriod re-queries with the period columns',
      build: () => AdminCertificatesCubit(certs, sites, pageSize: 2),
      act: (cubit) async {
        await cubit.load();
        await cubit.setPeriod(const PeriodRef(year: 2026, month: 10, half: 2));
      },
      skip: 2,
      expect: () => [
        AdminCertificatesLoaded(
          sites: allSites,
          records: [c1, c2],
          period: const PeriodRef(year: 2026, month: 10, half: 2),
          hasMore: true,
        ),
      ],
      verify: (_) {
        expect(calls.last[const Symbol('year')], 2026);
        expect(calls.last[const Symbol('month')], 10);
        expect(calls.last[const Symbol('half')], 2);
      },
    );

    blocTest<AdminCertificatesCubit, AdminCertificatesState>(
      'setStatus re-queries with that status',
      build: () => AdminCertificatesCubit(certs, sites, pageSize: 2),
      act: (cubit) async {
        await cubit.load();
        await cubit.setStatus(CertificateStatus.approved);
      },
      skip: 2,
      expect: () => [
        AdminCertificatesLoaded(
          sites: allSites,
          records: [c1, c2],
          status: CertificateStatus.approved,
          hasMore: true,
        ),
      ],
      verify: (_) => expect(calls.last[const Symbol('status')], CertificateStatus.approved),
    );

    blocTest<AdminCertificatesCubit, AdminCertificatesState>(
      'setQuery resolves to the matching site ids after the debounce',
      build: () => AdminCertificatesCubit(certs, sites, pageSize: 2),
      act: (cubit) async {
        await cubit.load();
        cubit.setQuery('a-1');
      },
      wait: const Duration(milliseconds: 400),
      skip: 2,
      expect: () => [
        AdminCertificatesLoaded(
          sites: allSites,
          records: [c1, c2],
          query: 'a-1',
          hasMore: true,
        ),
      ],
      verify: (_) {
        expect(calls, hasLength(2));
        expect(calls.last[const Symbol('siteIds')], ['s1']);
      },
    );

    blocTest<AdminCertificatesCubit, AdminCertificatesState>(
      'a query matching no site empties the list without querying the server',
      build: () => AdminCertificatesCubit(certs, sites, pageSize: 2),
      act: (cubit) async {
        await cubit.load();
        cubit.setQuery('zzz');
      },
      wait: const Duration(milliseconds: 400),
      skip: 2,
      expect: () => [
        AdminCertificatesLoaded(sites: allSites, records: const [], query: 'zzz'),
      ],
      verify: (_) => expect(calls, hasLength(1)),
    );

    blocTest<AdminCertificatesCubit, AdminCertificatesState>(
      'clearFilters drops every filter in a single query',
      build: () => AdminCertificatesCubit(certs, sites, pageSize: 2),
      act: (cubit) async {
        await cubit.load();
        await cubit.setSite('s2');
        await cubit.setPeriod(const PeriodRef(year: 2026, month: 10, half: 2));
        await cubit.setStatus(CertificateStatus.approved);
        cubit.setQuery('b-2');
        await cubit.clearFilters();
      },
      skip: 5,
      expect: () => [
        AdminCertificatesLoaded(sites: allSites, records: [c1, c2], hasMore: true),
      ],
      verify: (_) {
        expect(calls, hasLength(5));
        final last = calls.last;
        expect(last[const Symbol('siteIds')], isNull);
        expect(last[const Symbol('year')], isNull);
        expect(last[const Symbol('month')], isNull);
        expect(last[const Symbol('half')], isNull);
        expect(last[const Symbol('status')], isNull);
      },
    );

    blocTest<AdminCertificatesCubit, AdminCertificatesState>(
      'rapid typing queries once, with the last value',
      build: () => AdminCertificatesCubit(certs, sites, pageSize: 2),
      act: (cubit) async {
        await cubit.load();
        cubit.setQuery('b');
        cubit.setQuery('b-');
        cubit.setQuery('b-2');
      },
      wait: const Duration(milliseconds: 400),
      verify: (_) {
        expect(calls, hasLength(2));
        expect(calls.last[const Symbol('siteIds')], ['s2']);
      },
    );
  });

  group('request sequencing', () {
    /// The second query (the first filter change) is slow and the third is
    /// fast, so the slow response arrives last.
    void stubSlowSecondQuery() {
      var queries = 0;
      when(
        () => certs.listAll(
          siteIds: any(named: 'siteIds'),
          year: any(named: 'year'),
          month: any(named: 'month'),
          half: any(named: 'half'),
          status: any(named: 'status'),
          sort: any(named: 'sort'),
          limit: any(named: 'limit'),
          offset: any(named: 'offset'),
        ),
      ).thenAnswer((invocation) async {
        calls.add(invocation.namedArguments);
        queries += 1;
        if (queries == 2) {
          await Future<void>.delayed(const Duration(milliseconds: 60));
          return Right([c1]);
        }
        return Right([c3]);
      });
    }

    blocTest<AdminCertificatesCubit, AdminCertificatesState>(
      'a stale page does not replace a newer filter result',
      setUp: stubSlowSecondQuery,
      build: () => AdminCertificatesCubit(certs, sites, pageSize: 2),
      act: (cubit) async {
        await cubit.load();
        final stale = cubit.setSite('s1');
        final fresh = cubit.setSite('s2');
        await Future.wait([stale, fresh]);
      },
      verify: (cubit) {
        expect((cubit.state as AdminCertificatesLoaded).records, [c3]);
      },
    );
  });

  group('loadMore failure', () {
    blocTest<AdminCertificatesCubit, AdminCertificatesState>(
      'keeps the loaded page and reports the failure on the footer',
      build: () => AdminCertificatesCubit(certs, sites, pageSize: 2),
      act: (cubit) async {
        await cubit.load();
        when(
          () => certs.listAll(
            siteIds: any(named: 'siteIds'),
            year: any(named: 'year'),
            month: any(named: 'month'),
            half: any(named: 'half'),
            status: any(named: 'status'),
            sort: any(named: 'sort'),
            limit: any(named: 'limit'),
            offset: any(named: 'offset'),
          ),
        ).thenAnswer((_) async => const Left(NetworkFailure()));
        await cubit.loadMore();
      },
      skip: 2,
      expect: () => [
        AdminCertificatesLoaded(
          sites: allSites,
          records: [c1, c2],
          hasMore: true,
          loadingMore: true,
        ),
        AdminCertificatesLoaded(
          sites: allSites,
          records: [c1, c2],
          hasMore: true,
          loadMoreError: const NetworkFailure(),
        ),
      ],
    );
  });
}
