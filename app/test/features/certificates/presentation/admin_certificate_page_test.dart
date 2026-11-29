import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gawda_app/core/error/app_failure.dart';
import 'package:gawda_app/core/error/failure_message.dart';
import 'package:gawda_app/features/certificates/domain/entities/attachment.dart';
import 'package:gawda_app/features/certificates/domain/entities/attachment_kind.dart';
import 'package:gawda_app/features/certificates/domain/entities/certificate.dart';
import 'package:gawda_app/features/certificates/domain/entities/certificate_status.dart';
import 'package:gawda_app/features/certificates/domain/repositories/certificates_repository.dart';
import 'package:gawda_app/features/certificates/presentation/pages/admin_certificate_page.dart';
import 'package:gawda_app/core/error/result.dart';
import 'package:gawda_app/features/certificates/presentation/widgets/attachment_preview.dart'
    show UrlOpener;
import 'package:gawda_app/features/cumulative/domain/entities/site_cumulative_total.dart';
import 'package:gawda_app/features/cumulative/domain/repositories/cumulative_repository.dart';
import 'package:gawda_app/features/sites/domain/entities/site.dart';
import 'package:gawda_app/features/sites/domain/repositories/sites_repository.dart';
import 'package:gawda_app/l10n/gen/app_localizations_ar.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/localized_app.dart';

class MockCertificatesRepository extends Mock implements CertificatesRepository {}

class MockSitesRepository extends Mock implements SitesRepository {}

class MockCumulativeRepository extends Mock implements CumulativeRepository {}

SiteCumulativeTotal _totalsWithInclusive(String inclusive) => SiteCumulativeTotal(
  siteId: 's1',
  siteCode: 'A-1',
  siteName: 'برج الشمال',
  openingSettled: '0.00',
  openingUnsettled: '0.00',
  testsSinceCutoff: '0.00',
  testsPending: '0.00',
  collectedSinceCutoff: '0.00',
  testsTotal: '0.00',
  collectedTotal: '0.00',
  remaining: '0.00',
  testsTotalInclusive: inclusive,
  remainingInclusive: inclusive,
);

void main() {
  late MockCertificatesRepository certs;
  late MockSitesRepository sites;
  late MockCumulativeRepository cumulative;
  late List<Uri> opened;
  final l10n = AppLocalizationsAr();

  const alpha = Site(id: 's1', code: 'A-1', name: 'برج الشمال', isActive: true);

  Certificate certificateWith(CertificateStatus status, {String? declared}) => Certificate(
    id: 'c1',
    siteId: 's1',
    certificateDate: DateTime.utc(2026, 11, 10),
    periodYear: 2026,
    periodMonth: 11,
    periodHalf: 1,
    amount: '1250.50',
    status: status,
    declaredTestsTotal: declared,
    createdBy: 'u1',
    submittedAt: DateTime.utc(2026, 11, 11),
    createdAt: DateTime.utc(2026, 11, 10),
    updatedAt: DateTime.utc(2026, 11, 11),
  );

  Attachment attachmentWith({required String mime, required String name}) => Attachment(
    id: 'a1',
    certificateId: 'c1',
    kind: AttachmentKind.initial,
    storagePath: 'sites/s1/$name',
    fileName: name,
    mime: mime,
    sizeBytes: 1024,
    sha256: 'hash',
    uploadedBy: 'u1',
    uploadedAt: DateTime.utc(2026, 11, 10),
  );

  setUp(() {
    certs = MockCertificatesRepository();
    sites = MockSitesRepository();
    cumulative = MockCumulativeRepository();
    opened = [];
    when(() => sites.list()).thenAnswer((_) async => const Right([alpha]));
    when(() => certs.signedUrl(any())).thenAnswer(
      (_) async => const Right('https://files.test/signed'),
    );
  });

  Future<void> pumpPage(
    WidgetTester tester, {
    required CertificateStatus status,
    List<Attachment> attachments = const [],
    UrlOpener? urlOpener,
    String? declared,
    Result<List<SiteCumulativeTotal>> totals = const Right([]),
  }) async {
    final certificate = certificateWith(status, declared: declared);
    when(() => cumulative.siteTotals(siteId: 's1')).thenAnswer((_) async => totals);
    when(() => certs.getById('c1')).thenAnswer((_) async => Right(certificate));
    when(() => certs.listAttachments('c1')).thenAnswer((_) async => Right(attachments));
    when(() => certs.returnWithNote(any(), any())).thenAnswer(
      (_) async => Right(certificateWith(CertificateStatus.returned)),
    );

    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<CertificatesRepository>.value(value: certs),
          RepositoryProvider<SitesRepository>.value(value: sites),
          RepositoryProvider<CumulativeRepository>.value(value: cumulative),
        ],
        child: wrapLocalized(
          Scaffold(
            body: AdminCertificatePage(
              certificateId: 'c1',
              urlOpener:
                  urlOpener ??
                  (url) async {
                    opened.add(url);
                    return true;
                  },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('an in-review certificate offers approve and return, never reopen', (tester) async {
    await pumpPage(tester, status: CertificateStatus.inReview);

    expect(find.text(l10n.actionApproveForSigning), findsOneWidget);
    expect(find.text(l10n.actionReturn), findsOneWidget);
    expect(find.text(l10n.actionReopen), findsNothing);
  });

  testWidgets('an approved certificate offers only reopen', (tester) async {
    await pumpPage(tester, status: CertificateStatus.approved);

    expect(find.text(l10n.actionReopen), findsOneWidget);
    expect(find.text(l10n.actionApproveForSigning), findsNothing);
    expect(find.text(l10n.actionReturn), findsNothing);
  });

  testWidgets('an awaiting-signature certificate offers no review action', (tester) async {
    await pumpPage(tester, status: CertificateStatus.awaitingSignature);

    expect(find.text(l10n.actionApproveForSigning), findsNothing);
    expect(find.text(l10n.actionReturn), findsNothing);
    expect(find.text(l10n.actionReopen), findsNothing);
  });

  testWidgets('a draft certificate offers no review action', (tester) async {
    await pumpPage(tester, status: CertificateStatus.draft);

    expect(find.text(l10n.actionApproveForSigning), findsNothing);
    expect(find.text(l10n.actionReturn), findsNothing);
    expect(find.text(l10n.actionReopen), findsNothing);
  });

  testWidgets('the return dialog refuses a whitespace-only note and trims it', (tester) async {
    await pumpPage(tester, status: CertificateStatus.inReview);

    await tester.tap(find.text(l10n.actionReturn));
    await tester.pumpAndSettle();
    expect(find.text(l10n.returnDialogTitle), findsOneWidget);

    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.text(l10n.save));
    await tester.pumpAndSettle();

    expect(find.text(l10n.fieldRequired), findsOneWidget);
    verifyNever(() => certs.returnWithNote(any(), any()));

    await tester.enterText(find.byType(TextField), '  أعِد المبلغ  ');
    await tester.tap(find.text(l10n.save));
    await tester.pumpAndSettle();

    verify(() => certs.returnWithNote('c1', 'أعِد المبلغ')).called(1);
    expect(find.text(l10n.certificateReturned), findsOneWidget);
  });

  testWidgets('the reopen dialog refuses an empty reason and trims it', (tester) async {
    await pumpPage(tester, status: CertificateStatus.approved);
    when(() => certs.reopen(any(), any())).thenAnswer(
      (_) async => Right(certificateWith(CertificateStatus.awaitingSignature)),
    );

    await tester.tap(find.text(l10n.actionReopen));
    await tester.pumpAndSettle();
    expect(find.text(l10n.reopenDialogTitle), findsOneWidget);

    await tester.tap(find.text(l10n.save));
    await tester.pumpAndSettle();

    expect(find.text(l10n.fieldRequired), findsOneWidget);
    verifyNever(() => certs.reopen(any(), any()));

    await tester.enterText(find.byType(TextField), '  سبب الإعادة  ');
    await tester.tap(find.text(l10n.save));
    await tester.pumpAndSettle();

    verify(() => certs.reopen('c1', 'سبب الإعادة')).called(1);
    expect(find.text(l10n.certificateReopened), findsOneWidget);
  });

  testWidgets('an image attachment renders an Image preview', (tester) async {
    await pumpPage(
      tester,
      status: CertificateStatus.inReview,
      attachments: [attachmentWith(mime: 'image/jpeg', name: 'scan.jpg')],
    );

    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('a PDF attachment shows only the open action', (tester) async {
    await pumpPage(
      tester,
      status: CertificateStatus.inReview,
      attachments: [attachmentWith(mime: 'application/pdf', name: 'scan.pdf')],
    );

    expect(find.byType(Image), findsNothing);
    expect(find.text(l10n.attachmentOpen), findsOneWidget);
  });

  testWidgets('opening an attachment passes the signed URL to the injected opener', (tester) async {
    await pumpPage(
      tester,
      status: CertificateStatus.inReview,
      attachments: [attachmentWith(mime: 'application/pdf', name: 'scan.pdf')],
    );

    await tester.tap(find.text(l10n.attachmentOpen));
    await tester.pumpAndSettle();

    expect(opened, [Uri.parse('https://files.test/signed')]);
    verify(() => certs.signedUrl('sites/s1/scan.pdf')).called(1);
  });

  testWidgets('an attachment the device cannot open reports it', (tester) async {
    await pumpPage(
      tester,
      status: CertificateStatus.inReview,
      attachments: [attachmentWith(mime: 'application/pdf', name: 'scan.pdf')],
      urlOpener: (url) async => false,
    );

    await tester.tap(find.text(l10n.attachmentOpen));
    await tester.pumpAndSettle();

    expect(find.text(l10n.attachmentOpenFailed), findsOneWidget);
  });

  testWidgets('an opener that throws reports it instead of failing silently', (tester) async {
    await pumpPage(
      tester,
      status: CertificateStatus.inReview,
      attachments: [attachmentWith(mime: 'application/pdf', name: 'scan.pdf')],
      urlOpener: (url) async => throw Exception('no handler'),
    );

    await tester.tap(find.text(l10n.attachmentOpen));
    await tester.pumpAndSettle();

    expect(find.text(l10n.attachmentOpenFailed), findsOneWidget);
  });

  testWidgets('a failed action keeps the page and shows the mapped message in a SnackBar', (
    tester,
  ) async {
    await pumpPage(tester, status: CertificateStatus.inReview);
    when(
      () => certs.returnWithNote(any(), any()),
    ).thenAnswer((_) async => const Left(BusinessRuleFailure('invalid_transition')));

    await tester.tap(find.text(l10n.actionReturn));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'ملاحظة');
    await tester.tap(find.text(l10n.save));
    await tester.pumpAndSettle();

    expect(
      find.text(failureMessage(const BusinessRuleFailure('invalid_transition'), l10n)),
      findsOneWidget,
    );
    expect(find.text(l10n.actionReturn), findsOneWidget);
  });

  group('declared tests total', () {
    testWidgets(
      'a higher declared total shows both figures and the signed gap, above the actions',
      (
        tester,
      ) async {
        await pumpPage(
          tester,
          status: CertificateStatus.inReview,
          declared: '1025.00',
          totals: Right([_totalsWithInclusive('1000.00')]),
        );

        expect(find.text(l10n.declaredVarianceTitle), findsOneWidget);
        expect(find.text('1,025.00'), findsOneWidget);
        expect(find.text('1,000.00'), findsOneWidget);
        expect(find.text(l10n.declaredVarianceDiffers('+25.00')), findsOneWidget);
        expect(
          tester.getTopLeft(find.text(l10n.declaredVarianceTitle)).dy,
          lessThan(tester.getTopLeft(find.text(l10n.actionApproveForSigning)).dy),
        );
      },
    );

    testWidgets('a lower declared total shows a negative gap', (tester) async {
      await pumpPage(
        tester,
        status: CertificateStatus.inReview,
        declared: '975.00',
        totals: Right([_totalsWithInclusive('1000.00')]),
      );

      expect(find.text(l10n.declaredVarianceDiffers('-25.00')), findsOneWidget);
    });

    testWidgets('equal figures show the match line', (tester) async {
      await pumpPage(
        tester,
        status: CertificateStatus.inReview,
        declared: '1000',
        totals: Right([_totalsWithInclusive('1000.00')]),
      );

      expect(find.text(l10n.declaredVarianceMatches), findsOneWidget);
    });

    testWidgets('a certificate without a declared total says so', (tester) async {
      await pumpPage(
        tester,
        status: CertificateStatus.inReview,
        totals: Right([_totalsWithInclusive('1000.00')]),
      );

      expect(find.text(l10n.declaredVarianceMissing), findsOneWidget);
    });

    testWidgets('without site totals the page renders without the row', (tester) async {
      await pumpPage(
        tester,
        status: CertificateStatus.inReview,
        declared: '1025.00',
        totals: const Left(ForbiddenFailure()),
      );

      expect(tester.takeException(), isNull);
      expect(find.text(l10n.declaredVarianceTitle), findsNothing);
      expect(find.text(l10n.actionApproveForSigning), findsOneWidget);
      expect(find.text(l10n.actionReturn), findsOneWidget);
    });
  });
}
