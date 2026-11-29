import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gawda_app/core/error/app_failure.dart';
import 'package:gawda_app/features/certificates/domain/certificate_periods.dart';
import 'package:gawda_app/features/certificates/domain/entities/certificate_status.dart';
import 'package:gawda_app/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:gawda_app/features/dashboard/data/services/dashboard_service.dart';
import 'package:gawda_app/features/dashboard/domain/entities/dashboard_totals.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockDashboardService extends Mock implements DashboardService {}

const _period = PeriodRef(year: 2026, month: 11, half: 1);

void main() {
  late MockDashboardService service;
  late DashboardRepositoryImpl repo;

  setUp(() {
    service = MockDashboardService();
    repo = DashboardRepositoryImpl(service);
  });

  test('status counts pass the period and the site, and map the rows', () async {
    when(
      () => service.fetchStatusCounts(year: 2026, month: 11, half: 1, siteId: 's1'),
    ).thenAnswer(
      (_) async => [
        {'status': 'in_review', 'certificate_count': 3},
      ],
    );

    final result = await repo.statusCounts(_period, siteId: 's1');

    expect(result.getRight().toNullable(), [
      const StatusCount(status: CertificateStatus.inReview, count: 3),
    ]);
  });

  test('period totals pass the period and map the rows', () async {
    when(
      () => service.fetchSitePeriodTotals(year: 2026, month: 11, half: 1, siteId: null),
    ).thenAnswer(
      (_) async => [
        {
          'site_id': 's1',
          'site_code': 'A01',
          'site_name': 'برج الشمال',
          'certificate_count': 1,
          'total_amount': '100.00',
        },
      ],
    );

    final result = await repo.sitePeriodTotals(_period);

    expect(result.getRight().toNullable()!.single.totalAmount, '100.00');
  });

  test('lateness passes the period and maps the rows', () async {
    when(() => service.fetchPeriodLateness(year: 2026, month: 11, half: 1)).thenAnswer(
      (_) async => [
        {
          'site_id': 's1',
          'site_code': 'A01',
          'site_name': 'برج الشمال',
          'due_on': '2026-11-18',
          'lateness': 'not_submitted',
          'submitted_at': null,
          'has_draft': false,
        },
      ],
    );

    final result = await repo.periodLateness(_period);

    expect(result.getRight().toNullable()!.single.lateness, Lateness.notSubmitted);
  });

  test('an empty period is an empty list, never a failure', () async {
    when(() => service.fetchPeriodLateness(year: 2026, month: 11, half: 1)).thenAnswer(
      (_) async => [],
    );

    final result = await repo.periodLateness(_period);

    expect(result.getRight().toNullable(), isEmpty);
  });

  test('a refused read becomes a forbidden failure', () async {
    when(
      () => service.fetchStatusCounts(
        year: any(named: 'year'),
        month: any(named: 'month'),
        half: any(named: 'half'),
        siteId: any(named: 'siteId'),
      ),
    ).thenThrow(const PostgrestException(message: 'permission denied', code: '42501'));

    final result = await repo.statusCounts(_period);

    expect(result.getLeft().toNullable(), isA<ForbiddenFailure>());
  });

  test('a lost connection becomes a network failure', () async {
    when(
      () => service.fetchSitePeriodTotals(
        year: any(named: 'year'),
        month: any(named: 'month'),
        half: any(named: 'half'),
        siteId: any(named: 'siteId'),
      ),
    ).thenThrow(const SocketException('offline'));

    final result = await repo.sitePeriodTotals(_period);

    expect(result.getLeft().toNullable(), isA<NetworkFailure>());
  });
}
