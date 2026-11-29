import 'package:flutter_test/flutter_test.dart';
import 'package:gawda_app/features/certificates/domain/certificates_csv.dart';
import 'package:gawda_app/features/certificates/domain/entities/certificate.dart';
import 'package:gawda_app/features/certificates/domain/entities/certificate_status.dart';
import 'package:gawda_app/features/cumulative/domain/cumulative_csv.dart';
import 'package:gawda_app/features/cumulative/domain/entities/site_cumulative_total.dart';
import 'package:gawda_app/features/sites/domain/entities/site.dart';
import 'package:gawda_app/l10n/gen/app_localizations_ar.dart';

SiteCumulativeTotal _total(String id, String code, String name, String remaining) =>
    SiteCumulativeTotal(
      siteId: id,
      siteCode: code,
      siteName: name,
      openingSettled: '0.00',
      openingUnsettled: '0.00',
      testsSinceCutoff: '0.00',
      testsPending: '50.00',
      collectedSinceCutoff: '0.00',
      testsTotal: '1000.00',
      collectedTotal: '600.00',
      remaining: remaining,
      testsTotalInclusive: '1050.00',
      remainingInclusive: '450.00',
    );

void main() {
  final l10n = AppLocalizationsAr();

  group('cumulativeTotalsCsv', () {
    test('one row per site in name order, the five figures verbatim', () {
      final csv = cumulativeTotalsCsv([
        _total('s1', 'A01', 'برج الشمال', '400.00'),
        _total('s2', 'B02', 'المخزن القديم', '-120.00'),
      ], l10n);

      expect(csv.header, [
        l10n.siteNameLabel,
        l10n.siteCodeLabel,
        l10n.totalTests,
        l10n.totalTestsInclusive,
        l10n.totalCollected,
        l10n.totalRemaining,
        l10n.totalRemainingInclusive,
      ]);
      expect(csv.rows, [
        ['المخزن القديم', 'B02', '1000.00', '1050.00', '600.00', '-120.00', '450.00'],
        ['برج الشمال', 'A01', '1000.00', '1050.00', '600.00', '400.00', '450.00'],
      ]);
    });
  });

  group('certificatesCsv', () {
    test('one row per certificate with its site, period, date, amount, status and notes', () {
      final csv = certificatesCsv(
        [
          Certificate(
            id: 'c1',
            siteId: 's1',
            certificateDate: DateTime(2026, 11, 16),
            periodYear: 2026,
            periodMonth: 11,
            periodHalf: 2,
            amount: '1250.50',
            status: CertificateStatus.inReview,
            notes: 'دفعة, أولى',
            createdBy: 'u1',
            createdAt: DateTime.utc(2026, 11, 16),
            updatedAt: DateTime.utc(2026, 11, 16),
          ),
        ],
        const [Site(id: 's1', code: 'A01', name: 'برج الشمال', isActive: true)],
        l10n,
      );

      expect(csv.header, [
        l10n.siteNameLabel,
        l10n.siteCodeLabel,
        l10n.filterPeriod,
        l10n.certificateDate,
        l10n.certificateAmount,
        l10n.certificateStatus,
        l10n.certificateNotes,
      ]);
      expect(csv.rows.single, [
        'برج الشمال',
        'A01',
        l10n.periodLabel(2026, '11', 2),
        '2026-11-16',
        '1250.50',
        l10n.statusInReview,
        'دفعة, أولى',
      ]);
    });

    test('a site the caller cannot see keeps its row, with the id in place of a name', () {
      final csv = certificatesCsv(
        [
          Certificate(
            id: 'c1',
            siteId: 'hidden',
            certificateDate: DateTime(2026, 11, 1),
            periodYear: 2026,
            periodMonth: 11,
            periodHalf: 1,
            amount: '1',
            status: CertificateStatus.approved,
            createdBy: 'u1',
            createdAt: DateTime.utc(2026, 11, 1),
            updatedAt: DateTime.utc(2026, 11, 1),
          ),
        ],
        const [],
        l10n,
      );
      expect(csv.rows.single.take(2), ['hidden', '']);
      expect(csv.rows.single.last, '');
    });
  });
}
