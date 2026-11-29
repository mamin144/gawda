import 'package:flutter_test/flutter_test.dart';
import 'package:gawda_app/features/certificates/data/models/certificate_row.dart';
import 'package:gawda_app/features/certificates/data/services/certificates_service.dart';

/// A row shaped exactly like PostgREST sends it, with [amount] substituted.
Map<String, dynamic> rowWithAmount(Object? amount) => <String, dynamic>{
  'id': 'c1',
  'site_id': 's1',
  'certificate_date': '2026-03-01',
  'period_year': 2026,
  'period_month': 3,
  'period_half': 1,
  'amount': amount,
  'declared_tests_total': null,
  'notes': null,
  'status': 'draft',
  'return_note': null,
  'created_by': 'u1',
  'submitted_at': null,
  'locked_at': null,
  'deleted_at': null,
  'created_at': '2026-03-01T08:00:00+00:00',
  'updated_at': '2026-03-01T08:00:00+00:00',
};

void main() {
  group('CertificateRow.fromJson amount', () {
    test('keeps the exact decimal string of a text-cast amount', () {
      expect(CertificateRow.fromJson(rowWithAmount('1250000.00')).amount, '1250000.00');
    });

    test('accepts the JSON number PostgREST sends for an uncast numeric', () {
      expect(CertificateRow.fromJson(rowWithAmount(1250000.00)).amount, '1250000.00');
    });

    test('keeps the piasters of a JSON number with decimals', () {
      expect(CertificateRow.fromJson(rowWithAmount(1310500.5)).amount, '1310500.50');
    });

    test('accepts a JSON integer', () {
      expect(CertificateRow.fromJson(rowWithAmount(1180000)).amount, '1180000.00');
    });

    test('rejects a type that is neither text nor a number', () {
      expect(
        () => CertificateRow.fromJson(rowWithAmount(<String, dynamic>{})),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('CertificateRow.fromJson declaredTestsTotal', () {
    Map<String, dynamic> rowWithDeclared(Object? declared) =>
        Map<String, dynamic>.from(rowWithAmount('1500.00'))..['declared_tests_total'] = declared;

    test('is null when the site declared nothing', () {
      expect(CertificateRow.fromJson(rowWithDeclared(null)).declaredTestsTotal, isNull);
    });

    test('keeps the exact decimal string of a text-cast figure', () {
      expect(
        CertificateRow.fromJson(rowWithDeclared('1234.50')).declaredTestsTotal,
        '1234.50',
      );
    });

    test('fills the piasters of a JSON number', () {
      expect(
        CertificateRow.fromJson(rowWithDeclared(1234.5)).declaredTestsTotal,
        '1234.50',
      );
    });

    test('rejects a type that is neither text nor a number', () {
      expect(
        () => CertificateRow.fromJson(rowWithDeclared(<String, dynamic>{})),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('SupabaseCertificatesService.certColumns', () {
    test('asks PostgREST to cast amount to text so no money crosses as a double', () {
      expect(SupabaseCertificatesService.certColumns, contains('amount:amount::text'));
      expect(SupabaseCertificatesService.certColumns, isNot(contains(RegExp(r'(^|, )amount,'))));
    });

    test('casts the declared cumulative tests total to text as well', () {
      expect(
        SupabaseCertificatesService.certColumns,
        contains('declared_tests_total:declared_tests_total::text'),
      );
    });
  });
}
