import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gawda_app/core/error/app_failure.dart';
import 'package:gawda_app/features/certificates/domain/entities/attachment.dart';
import 'package:gawda_app/features/certificates/domain/entities/attachment_kind.dart';
import 'package:gawda_app/features/certificates/domain/entities/certificate.dart';
import 'package:gawda_app/features/certificates/domain/entities/certificate_status.dart';
import 'package:gawda_app/features/certificates/domain/repositories/certificates_repository.dart';
import 'package:gawda_app/features/certificates/presentation/bloc/admin_certificate_cubit.dart';
import 'package:gawda_app/features/cumulative/domain/entities/site_cumulative_total.dart';
import 'package:gawda_app/features/cumulative/domain/repositories/cumulative_repository.dart';
import 'package:gawda_app/features/sites/domain/entities/site.dart';
import 'package:gawda_app/features/sites/domain/repositories/sites_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockCertificatesRepository extends Mock implements CertificatesRepository {}

class MockSitesRepository extends Mock implements SitesRepository {}

class MockCumulativeRepository extends Mock implements CumulativeRepository {}

void main() {
  late MockCertificatesRepository certs;
  late MockSitesRepository sites;
  late MockCumulativeRepository cumulative;

  const alphaTotals = SiteCumulativeTotal(
    siteId: 's1',
    siteCode: 'A-1',
    siteName: 'برج الشمال',
    openingSettled: '0.00',
    openingUnsettled: '0.00',
    testsSinceCutoff: '1000.00',
    testsPending: '1250.50',
    collectedSinceCutoff: '0.00',
    testsTotal: '1000.00',
    collectedTotal: '0.00',
    remaining: '1000.00',
    testsTotalInclusive: '2250.50',
    remainingInclusive: '2250.50',
  );

  const alpha = Site(id: 's1', code: 'A-1', name: 'برج الشمال', isActive: true);
  const beta = Site(id: 's2', code: 'B-2', name: 'Beta Yard', isActive: true);

  Certificate cert({CertificateStatus status = CertificateStatus.inReview}) => Certificate(
    id: 'c1',
    siteId: 's1',
    certificateDate: DateTime.utc(2026, 11, 10),
    periodYear: 2026,
    periodMonth: 11,
    periodHalf: 1,
    amount: '1250.50',
    status: status,
    createdBy: 'u1',
    submittedAt: DateTime.utc(2026, 11, 11),
    createdAt: DateTime.utc(2026, 11, 10),
    updatedAt: DateTime.utc(2026, 11, 11),
  );

  final inReview = cert();
  final approved = cert(status: CertificateStatus.approved);

  final scan = Attachment(
    id: 'a1',
    certificateId: 'c1',
    kind: AttachmentKind.initial,
    storagePath: 's1/c1/scan.jpg',
    fileName: 'scan.jpg',
    mime: 'image/jpeg',
    sizeBytes: 2048,
    sha256: 'abc',
    uploadedBy: 'u1',
    uploadedAt: DateTime.utc(2026, 11, 11),
  );

  setUp(() {
    certs = MockCertificatesRepository();
    sites = MockSitesRepository();
    when(() => certs.getById('c1')).thenAnswer((_) async => Right(inReview));
    when(() => certs.listAttachments('c1')).thenAnswer((_) async => Right([scan]));
    when(() => sites.list()).thenAnswer((_) async => const Right([alpha, beta]));
    // By default the totals read finds no row, so the expectations below that
    // predate the variance keep siteTotals null.
    cumulative = MockCumulativeRepository();
    when(
      () => cumulative.siteTotals(siteId: any(named: 'siteId')),
    ).thenAnswer((_) async => const Right([]));
  });

  AdminCertificateCubit build() => AdminCertificateCubit(certs, sites, cumulative);

  group('site totals', () {
    blocTest<AdminCertificateCubit, AdminCertificateState>(
      'reads the certificate site totals for the variance row',
      build: build,
      setUp: () => when(
        () => cumulative.siteTotals(siteId: 's1'),
      ).thenAnswer((_) async => const Right([alphaTotals])),
      act: (cubit) => cubit.open('c1'),
      expect: () => [
        const AdminCertificateLoading(),
        AdminCertificateLoaded(
          certificate: inReview,
          attachments: [scan],
          site: alpha,
          siteTotals: alphaTotals,
        ),
      ],
    );

    blocTest<AdminCertificateCubit, AdminCertificateState>(
      'a failed totals read leaves the review usable without the row',
      build: build,
      setUp: () => when(
        () => cumulative.siteTotals(siteId: any(named: 'siteId')),
      ).thenAnswer((_) async => const Left(ForbiddenFailure())),
      act: (cubit) => cubit.open('c1'),
      expect: () => [
        const AdminCertificateLoading(),
        AdminCertificateLoaded(certificate: inReview, attachments: [scan], site: alpha),
      ],
    );

    blocTest<AdminCertificateCubit, AdminCertificateState>(
      'an approval keeps the totals on screen',
      build: build,
      setUp: () {
        when(
          () => cumulative.siteTotals(siteId: 's1'),
        ).thenAnswer((_) async => const Right([alphaTotals]));
        when(
          () => certs.approveForSigning('c1'),
        ).thenAnswer((_) async => Right(cert(status: CertificateStatus.awaitingSignature)));
      },
      act: (cubit) async {
        await cubit.open('c1');
        await cubit.approveForSigning();
      },
      skip: 3,
      expect: () => [
        AdminCertificateLoaded(
          certificate: cert(status: CertificateStatus.awaitingSignature),
          attachments: [scan],
          site: alpha,
          siteTotals: alphaTotals,
        ),
      ],
    );
  });

  group('open', () {
    blocTest<AdminCertificateCubit, AdminCertificateState>(
      'loads the certificate, its attachments and its site',
      build: build,
      act: (cubit) => cubit.open('c1'),
      expect: () => [
        const AdminCertificateLoading(),
        AdminCertificateLoaded(certificate: inReview, attachments: [scan], site: alpha),
      ],
    );

    blocTest<AdminCertificateCubit, AdminCertificateState>(
      'emits an error when the certificate cannot be read',
      build: build,
      setUp: () {
        when(() => certs.getById('c1')).thenAnswer((_) async => const Left(NetworkFailure()));
      },
      act: (cubit) => cubit.open('c1'),
      expect: () => [
        const AdminCertificateLoading(),
        const AdminCertificateError(NetworkFailure()),
      ],
    );

    blocTest<AdminCertificateCubit, AdminCertificateState>(
      'emits an error when the attachments cannot be read',
      build: build,
      setUp: () {
        when(() => certs.listAttachments('c1'))
            .thenAnswer((_) async => const Left(ServerFailure()));
      },
      act: (cubit) => cubit.open('c1'),
      expect: () => [
        const AdminCertificateLoading(),
        const AdminCertificateError(ServerFailure()),
      ],
    );

    blocTest<AdminCertificateCubit, AdminCertificateState>(
      'leaves the site null when the caller cannot see the site list',
      build: build,
      setUp: () {
        when(() => sites.list()).thenAnswer((_) async => const Right([beta]));
      },
      act: (cubit) => cubit.open('c1'),
      expect: () => [
        const AdminCertificateLoading(),
        AdminCertificateLoaded(certificate: inReview, attachments: [scan]),
      ],
    );
  });

  group('actions', () {
    test('approveForSigning shows the returned row and refreshes attachments', () async {
      when(() => certs.approveForSigning('c1')).thenAnswer((_) async => Right(approved));
      final cubit = build();
      await cubit.open('c1');

      final ok = await cubit.approveForSigning();

      expect(ok, isTrue);
      verify(() => certs.approveForSigning('c1')).called(1);
      // The RPC's own row is shown, so the certificate is never re-read.
      verify(() => certs.getById('c1')).called(1);
      verify(() => certs.listAttachments('c1')).called(2);
      expect(
        cubit.state,
        AdminCertificateLoaded(certificate: approved, attachments: [scan], site: alpha),
      );
      await cubit.close();
    });

    test('returnWithNote passes the note through', () async {
      when(() => certs.returnWithNote('c1', 'المبلغ غير مطابق')).thenAnswer(
        (_) async => Right(cert(status: CertificateStatus.returned)),
      );
      final cubit = build();
      await cubit.open('c1');

      final ok = await cubit.returnWithNote('المبلغ غير مطابق');

      expect(ok, isTrue);
      verify(() => certs.returnWithNote('c1', 'المبلغ غير مطابق')).called(1);
      await cubit.close();
    });

    test('reopen passes the reason through', () async {
      when(() => certs.reopen('c1', 'خطأ إداري')).thenAnswer((_) async => Right(inReview));
      final cubit = build();
      await cubit.open('c1');

      final ok = await cubit.reopen('خطأ إداري');

      expect(ok, isTrue);
      verify(() => certs.reopen('c1', 'خطأ إداري')).called(1);
      await cubit.close();
    });

    test('a failed action keeps the certificate, sets actionError and returns false', () async {
      when(
        () => certs.approveForSigning('c1'),
      ).thenAnswer((_) async => const Left(BusinessRuleFailure('invalid_transition')));
      final cubit = build();
      await cubit.open('c1');

      final ok = await cubit.approveForSigning();

      expect(ok, isFalse);
      expect(
        cubit.state,
        AdminCertificateLoaded(
          certificate: inReview,
          attachments: [scan],
          site: alpha,
          actionError: const BusinessRuleFailure('invalid_transition'),
        ),
      );
      verify(() => certs.getById('c1')).called(1);
      await cubit.close();
    });

    test('a successful action survives a failed attachment refresh', () async {
      when(() => certs.approveForSigning('c1')).thenAnswer((_) async => Right(approved));
      final cubit = build();
      await cubit.open('c1');
      when(() => certs.listAttachments('c1')).thenAnswer((_) async => const Left(NetworkFailure()));

      final ok = await cubit.approveForSigning();

      expect(ok, isTrue);
      expect(
        cubit.state,
        AdminCertificateLoaded(
          certificate: approved,
          attachments: [scan],
          site: alpha,
          actionError: const NetworkFailure(),
        ),
      );
      await cubit.close();
    });

    test('an action before open does nothing and returns false', () async {
      final cubit = build();

      expect(await cubit.approveForSigning(), isFalse);
      verifyNever(() => certs.approveForSigning(any()));
      await cubit.close();
    });
  });

  group('signedUrlFor', () {
    test('re-signs on every call (the URL lives five minutes)', () async {
      var calls = 0;
      when(() => certs.signedUrl(scan.storagePath)).thenAnswer((_) async {
        calls++;
        return Right('https://example.test/signed/$calls');
      });
      final cubit = build();
      await cubit.open('c1');

      expect(await cubit.signedUrlFor(scan), 'https://example.test/signed/1');
      expect(await cubit.signedUrlFor(scan), 'https://example.test/signed/2');
      expect(calls, 2);
      await cubit.close();
    });

    test('returns null and sets actionError when signing fails', () async {
      when(
        () => certs.signedUrl(scan.storagePath),
      ).thenAnswer((_) async => const Left(NetworkFailure()));
      final cubit = build();
      await cubit.open('c1');

      expect(await cubit.signedUrlFor(scan), isNull);
      expect(
        (cubit.state as AdminCertificateLoaded).actionError,
        const NetworkFailure(),
      );
      await cubit.close();
    });
  });
}
