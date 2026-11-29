import 'package:flutter_test/flutter_test.dart';
import 'package:gawda_app/features/certificates/domain/entities/certificate_status.dart';
import 'package:gawda_app/features/dashboard/domain/entities/dashboard_totals.dart';

void main() {
  group('SitePeriodTotal.fromJson', () {
    test('maps the RPC row and keeps the amount as the text it arrived as', () {
      final total = SitePeriodTotal.fromJson(const {
        'site_id': 's1',
        'site_code': 'A01',
        'site_name': 'برج الشمال',
        'certificate_count': 2,
        'total_amount': '1250.50',
      });

      expect(
        total,
        const SitePeriodTotal(
          siteId: 's1',
          siteCode: 'A01',
          siteName: 'برج الشمال',
          certificateCount: 2,
          totalAmount: '1250.50',
        ),
      );
    });

    test('accepts a count that arrives as a num', () {
      final total = SitePeriodTotal.fromJson(const {
        'site_id': 's1',
        'site_code': 'A01',
        'site_name': 'x',
        'certificate_count': 3.0,
        'total_amount': '0',
      });
      expect(total.certificateCount, 3);
    });

    test('refuses an amount that arrives as a JSON number', () {
      // Review Focus 1: a numeric left uncast would pass every widget test and
      // fail on the device; it must fail loudly here instead.
      expect(
        () => SitePeriodTotal.fromJson(const {
          'site_id': 's1',
          'site_code': 'A01',
          'site_name': 'x',
          'certificate_count': 1,
          'total_amount': 1250.5,
        }),
        throwsFormatException,
      );
    });
  });

  group('StatusCount.fromJson', () {
    test('maps every database status', () {
      for (final status in CertificateStatus.values) {
        expect(
          StatusCount.fromJson({'status': status.toDb(), 'certificate_count': 4}),
          StatusCount(status: status, count: 4),
        );
      }
    });

    test('refuses an unknown status', () {
      expect(
        () => StatusCount.fromJson(const {'status': 'archived', 'certificate_count': 1}),
        throwsFormatException,
      );
    });
  });

  group('PeriodLateness.fromJson', () {
    test('maps a site that never submitted', () {
      expect(
        PeriodLateness.fromJson(const {
          'site_id': 's1',
          'site_code': 'A01',
          'site_name': 'برج الشمال',
          'due_on': '2026-11-18',
          'lateness': 'not_submitted',
          'submitted_at': null,
          'has_draft': true,
        }),
        PeriodLateness(
          siteId: 's1',
          siteCode: 'A01',
          siteName: 'برج الشمال',
          dueOn: DateTime.utc(2026, 11, 18),
          lateness: Lateness.notSubmitted,
          submittedAt: null,
          hasDraft: true,
        ),
      );
    });

    test('maps a site that submitted after the due day', () {
      final late = PeriodLateness.fromJson(const {
        'site_id': 's2',
        'site_code': 'B02',
        'site_name': 'x',
        'due_on': '2026-12-03',
        'lateness': 'submitted_late',
        'submitted_at': '2026-12-04T08:30:00+00:00',
        'has_draft': false,
      });
      expect(late.lateness, Lateness.submittedLate);
      expect(late.submittedAt, DateTime.utc(2026, 12, 4, 8, 30));
      expect(late.dueOn, DateTime.utc(2026, 12, 3));
    });

    test('refuses an unknown lateness', () {
      expect(
        () => PeriodLateness.fromJson(const {
          'site_id': 's1',
          'site_code': 'A01',
          'site_name': 'x',
          'due_on': '2026-11-18',
          'lateness': 'very_late',
          'submitted_at': null,
          'has_draft': false,
        }),
        throwsFormatException,
      );
    });
  });
}
