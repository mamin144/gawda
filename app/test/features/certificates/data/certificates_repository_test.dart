import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gawda_app/core/error/app_failure.dart';
import 'package:gawda_app/features/certificates/data/repositories/certificates_repository_impl.dart';
import 'package:gawda_app/features/certificates/data/services/certificates_service.dart';
import 'package:gawda_app/features/certificates/domain/certificate_periods.dart';
import 'package:gawda_app/features/certificates/domain/entities/certificate_status.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockCertificatesService extends Mock implements CertificatesService {}

const _certRow = <String, dynamic>{
  'id': 'c1',
  'site_id': 's1',
  'certificate_date': '2026-03-01',
  'period_year': 2026,
  'period_month': 3,
  'period_half': 1,
  'amount': '1500.00',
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

const _attRow = <String, dynamic>{
  'id': 'a1',
  'certificate_id': 'c1',
  'kind': 'initial',
  'storage_path': 's1/2026/3/1/x.pdf',
  'file_name': 'x.pdf',
  'mime': 'application/pdf',
  'size_bytes': 10,
  'sha256': 'aa',
  'uploaded_by': 'u1',
  'uploaded_at': '2026-03-01T08:00:00+00:00',
  'deleted_at': '2026-03-02T08:00:00+00:00',
  'deleted_by': 'u1',
  'delete_reason': null,
};

void main() {
  late MockCertificatesService service;
  late CertificatesRepositoryImpl repo;

  setUpAll(() {
    registerFallbackValue(CertificateSort.newestByDate);
  });

  setUp(() {
    service = MockCertificatesService();
    repo = CertificatesRepositoryImpl(service);
  });

  test('createDraft sends the local date and no status', () async {
    when(() => service.insertCertificate(any())).thenAnswer((_) async => _certRow);

    final result = await repo.createDraft(
      siteId: 's1',
      certificateDate: DateTime(2026, 3, 1),
      amount: '1500.00',
    );

    expect(result.isRight(), isTrue);
    final sent =
        verify(() => service.insertCertificate(captureAny())).captured.single
            as Map<String, dynamic>;
    expect(sent.containsKey('status'), isFalse);
    expect(sent['certificate_date'], '2026-03-01');
    expect(sent['site_id'], 's1');
  });

  test('createDraft carries the declared cumulative tests total when the site gave one', () async {
    when(() => service.insertCertificate(any())).thenAnswer((_) async => _certRow);

    await repo.createDraft(
      siteId: 's1',
      certificateDate: DateTime(2026, 3, 1),
      amount: '1500.00',
      declaredTestsTotal: '98000.00',
    );

    final sent =
        verify(() => service.insertCertificate(captureAny())).captured.single
            as Map<String, dynamic>;
    expect(sent['declared_tests_total'], '98000.00');
  });

  test('createDraft omits the declared total entirely when the site gave none', () async {
    when(() => service.insertCertificate(any())).thenAnswer((_) async => _certRow);

    await repo.createDraft(
      siteId: 's1',
      certificateDate: DateTime(2026, 3, 1),
      amount: '1500.00',
    );

    final sent =
        verify(() => service.insertCertificate(captureAny())).captured.single
            as Map<String, dynamic>;
    expect(sent.containsKey('declared_tests_total'), isFalse);
  });

  test('updateDraft sends only the declared total when that is all that changed', () async {
    when(() => service.updateCertificate(any(), any())).thenAnswer((_) async => _certRow);

    await repo.updateDraft('c1', declaredTestsTotal: '98000.00');

    final sent =
        verify(() => service.updateCertificate('c1', captureAny())).captured.single
            as Map<String, dynamic>;
    expect(sent, {'declared_tests_total': '98000.00'});
  });

  test('updateDraft sends the local date', () async {
    when(() => service.updateCertificate(any(), any())).thenAnswer((_) async => _certRow);

    await repo.updateDraft('c1', certificateDate: DateTime(2026, 3, 1));

    final sent =
        verify(() => service.updateCertificate('c1', captureAny())).captured.single
            as Map<String, dynamic>;
    expect(sent, {'certificate_date': '2026-03-01'});
  });

  test('delete calls the delete_certificate RPC with the id', () async {
    when(() => service.deleteCertificate(any())).thenAnswer((_) async => _certRow);

    expect(await repo.delete('c1'), const Right<AppFailure, Unit>(unit));
    verify(() => service.deleteCertificate('c1')).called(1);
  });

  test('delete maps invalid_transition to BusinessRuleFailure', () async {
    when(() => service.deleteCertificate(any()))
        .thenThrow(const PostgrestException(message: 'invalid_transition', code: 'P0001'));

    expect(
      await repo.delete('c1'),
      const Left<AppFailure, Unit>(BusinessRuleFailure('invalid_transition')),
    );
  });

  test('removeAttachment calls the remove_attachment RPC', () async {
    when(() => service.removeAttachment(any())).thenAnswer((_) async => _attRow);

    expect(await repo.removeAttachment('a1'), const Right<AppFailure, Unit>(unit));
    verify(() => service.removeAttachment('a1')).called(1);
  });

  test('removeAttachment maps forbidden to ForbiddenFailure', () async {
    when(() => service.removeAttachment(any()))
        .thenThrow(const PostgrestException(message: 'forbidden', code: 'P0001'));

    expect(await repo.removeAttachment('a1'), const Left<AppFailure, Unit>(ForbiddenFailure()));
  });

  test('listAll passes every filter through and maps the rows', () async {
    when(
      () => service.fetchAll(
        siteIds: any(named: 'siteIds'),
        year: any(named: 'year'),
        month: any(named: 'month'),
        half: any(named: 'half'),
        status: any(named: 'status'),
        sort: any(named: 'sort'),
        limit: any(named: 'limit'),
        offset: any(named: 'offset'),
      ),
    ).thenAnswer((_) async => [_certRow]);

    final result = await repo.listAll(
      siteIds: const ['s1', 's2'],
      year: 2026,
      month: 3,
      half: 1,
      status: CertificateStatus.inReview,
      sort: CertificateSort.oldestBySubmission,
      limit: 50,
      offset: 100,
    );

    expect(result.getRight().toNullable()!.single.id, 'c1');
    verify(
      () => service.fetchAll(
        siteIds: const ['s1', 's2'],
        year: 2026,
        month: 3,
        half: 1,
        status: CertificateStatus.inReview,
        sort: CertificateSort.oldestBySubmission,
        limit: 50,
        offset: 100,
      ),
    ).called(1);
  });

  test('listAll without filters sends nulls and the default sort', () async {
    when(
      () => service.fetchAll(
        siteIds: any(named: 'siteIds'),
        year: any(named: 'year'),
        month: any(named: 'month'),
        half: any(named: 'half'),
        status: any(named: 'status'),
        sort: any(named: 'sort'),
        limit: any(named: 'limit'),
        offset: any(named: 'offset'),
      ),
    ).thenAnswer((_) async => const []);

    await repo.listAll();

    verify(
      () => service.fetchAll(
        siteIds: null,
        year: null,
        month: null,
        half: null,
        status: null,
        sort: CertificateSort.newestByDate,
        limit: 100,
        offset: 0,
      ),
    ).called(1);
  });

  test('approveForSigning calls the RPC and maps the returned row', () async {
    when(() => service.approveCertificateForSigning(any())).thenAnswer((_) async => _certRow);

    final result = await repo.approveForSigning('c1');

    expect(result.getRight().toNullable()!.id, 'c1');
    verify(() => service.approveCertificateForSigning('c1')).called(1);
  });

  test('approveForSigning maps an RPC row whose amount is a JSON number', () async {
    // The transition RPCs `returns public.certificates`, so PostgREST cannot be
    // asked to cast `amount` to text: it arrives as a JSON number.
    when(() => service.approveCertificateForSigning(any())).thenAnswer(
      (_) async => <String, dynamic>{..._certRow, 'amount': 1500.0},
    );

    final result = await repo.approveForSigning('c1');

    expect(result.getRight().toNullable()!.amount, '1500.00');
  });

  test('returnWithNote passes the note through', () async {
    when(() => service.returnCertificate(any(), any())).thenAnswer((_) async => _certRow);

    final result = await repo.returnWithNote('c1', 'المبلغ غير مطابق');

    expect(result.getRight().toNullable()!.id, 'c1');
    verify(() => service.returnCertificate('c1', 'المبلغ غير مطابق')).called(1);
  });

  test('reopen passes the reason through', () async {
    when(() => service.reopenCertificate(any(), any())).thenAnswer((_) async => _certRow);

    final result = await repo.reopen('c1', 'خطأ إداري');

    expect(result.getRight().toNullable()!.id, 'c1');
    verify(() => service.reopenCertificate('c1', 'خطأ إداري')).called(1);
  });

  test('returnWithNote maps return_note_required to BusinessRuleFailure', () async {
    when(
      () => service.returnCertificate(any(), any()),
    ).thenThrow(const PostgrestException(message: 'return_note_required', code: 'P0001'));

    expect(
      (await repo.returnWithNote('c1', '')).getLeft().toNullable(),
      const BusinessRuleFailure('return_note_required'),
    );
  });

  test('reopen maps reopen_reason_required to BusinessRuleFailure', () async {
    when(
      () => service.reopenCertificate(any(), any()),
    ).thenThrow(const PostgrestException(message: 'reopen_reason_required', code: 'P0001'));

    expect(
      (await repo.reopen('c1', '')).getLeft().toNullable(),
      const BusinessRuleFailure('reopen_reason_required'),
    );
  });

  test('approveForSigning maps forbidden to ForbiddenFailure', () async {
    when(
      () => service.approveCertificateForSigning(any()),
    ).thenThrow(const PostgrestException(message: 'forbidden', code: 'P0001'));

    expect(
      (await repo.approveForSigning('c1')).getLeft().toNullable(),
      const ForbiddenFailure(),
    );
  });

  test('approveForSigning maps invalid_transition to BusinessRuleFailure', () async {
    when(
      () => service.approveCertificateForSigning(any()),
    ).thenThrow(const PostgrestException(message: 'invalid_transition', code: 'P0001'));

    expect(
      (await repo.approveForSigning('c1')).getLeft().toNullable(),
      const BusinessRuleFailure('invalid_transition'),
    );
  });
}
