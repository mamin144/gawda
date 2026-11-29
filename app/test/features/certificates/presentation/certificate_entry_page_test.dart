import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gawda_app/core/error/app_failure.dart';
import 'package:gawda_app/features/auth/domain/entities/app_user.dart';
import 'package:gawda_app/features/auth/presentation/bloc/session_cubit.dart';
import 'package:gawda_app/features/certificates/domain/certificate_periods.dart';
import 'package:gawda_app/features/certificates/domain/entities/attachment.dart';
import 'package:gawda_app/features/certificates/domain/entities/attachment_kind.dart';
import 'package:gawda_app/features/certificates/domain/entities/certificate.dart';
import 'package:gawda_app/features/certificates/domain/entities/certificate_status.dart';
import 'package:gawda_app/features/certificates/domain/repositories/certificates_repository.dart';
import 'package:gawda_app/features/certificates/presentation/bloc/certificate_cubit.dart';
import 'package:gawda_app/features/certificates/presentation/certificate_labels.dart';
import 'package:gawda_app/features/certificates/presentation/pages/certificate_entry_page.dart';
import 'package:gawda_app/features/certificates/presentation/widgets/period_picker.dart';
import 'package:gawda_app/features/sites/domain/entities/site.dart';
import 'package:gawda_app/features/sites/domain/repositories/sites_repository.dart';
import 'package:gawda_app/l10n/gen/app_localizations_ar.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/localized_app.dart';

class MockCertificatesRepository extends Mock implements CertificatesRepository {}

class MockSitesRepository extends Mock implements SitesRepository {}

class MockSessionCubit extends Mock implements SessionCubit {}

/// Records picker calls and cancels them (no file chosen).
class _CancelPicker extends FilePicker {
  int calls = 0;

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    dynamic Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = true,
    int compressionQuality = 30,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async {
    calls++;
    return null;
  }
}

Certificate _cert({CertificateStatus status = CertificateStatus.draft}) => Certificate(
  id: 'c1',
  siteId: 's1',
  certificateDate: DateTime(2026, 3, 1),
  periodYear: 2026,
  periodMonth: 3,
  periodHalf: 1,
  amount: '1500',
  status: status,
  createdBy: 'u1',
  createdAt: DateTime.utc(2026, 3, 1),
  updatedAt: DateTime.utc(2026, 3, 1),
);

final _att = Attachment(
  id: 'a1',
  certificateId: 'c1',
  kind: AttachmentKind.initial,
  storagePath: 's1/2026/3/1/x.pdf',
  fileName: 'invoice.pdf',
  mime: 'application/pdf',
  sizeBytes: 10,
  sha256: 'aa',
  uploadedBy: 'u1',
  uploadedAt: DateTime.utc(2026, 3, 1),
);

final _signed = Attachment(
  id: 'a2',
  certificateId: 'c1',
  kind: AttachmentKind.signed,
  storagePath: 's1/2026/3/1/signed.pdf',
  fileName: 'signed.pdf',
  mime: 'application/pdf',
  sizeBytes: 10,
  sha256: 'bb',
  uploadedBy: 'u1',
  uploadedAt: DateTime.utc(2026, 3, 2),
);

const _s1 = Site(id: 's1', code: 'A01', name: 'North Tower', isActive: true);
const _s2 = Site(id: 's2', code: 'B02', name: 'Old Depot', isActive: true);

void main() {
  final l10n = AppLocalizationsAr();
  late MockCertificatesRepository certs;
  late MockSitesRepository sites;
  late MockSessionCubit session;

  setUpAll(() => registerFallbackValue(DateTime(2026)));

  setUp(() {
    certs = MockCertificatesRepository();
    sites = MockSitesRepository();
    session = MockSessionCubit();
    const user = AppUser(id: 'u1', fullName: 'Site', role: UserRole.siteUser, isActive: true);
    when(() => session.state).thenReturn(const SessionAuthenticated(user));
    when(() => session.stream).thenAnswer((_) => const Stream.empty());
    when(() => session.close()).thenAnswer((_) async {});
    when(() => sites.list()).thenAnswer((_) async => const Right([_s1, _s2]));
    when(
      () => certs.createDraft(
        siteId: any(named: 'siteId'),
        certificateDate: any(named: 'certificateDate'),
        amount: any(named: 'amount'),
        notes: any(named: 'notes'),
      ),
    ).thenAnswer((_) async => Right(_cert()));
  });

  Future<CertificateCubit> pump(
    WidgetTester tester, {
    Map<String, String> computedTestsTotals = const {'s1': '1000.00'},
  }) async {
    final cubit = CertificateCubit(certs, sites, autoSaveDelay: const Duration(milliseconds: 10));
    addTearDown(cubit.close);
    await cubit.loadSites();
    await tester.pumpWidget(
      wrapLocalized(
        MultiBlocProvider(
          providers: [
            BlocProvider<SessionCubit>.value(value: session),
            BlocProvider.value(value: cubit),
          ],
          child: Scaffold(body: CertificateEntryBody(computedTestsTotals: computedTestsTotals)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return cubit;
  }

  Future<void> openExisting(
    WidgetTester tester,
    CertificateCubit cubit,
    Certificate cert, [
    List<Attachment>? atts,
  ]) async {
    when(() => certs.getById(any())).thenAnswer((_) async => Right(cert));
    when(() => certs.listAttachments(any())).thenAnswer((_) async => Right(atts ?? [_att]));
    await cubit.openCertificate('c1');
    await tester.pumpAndSettle();
  }

  Finder amountField() => find.widgetWithText(TextFormField, l10n.certificateAmount);

  testWidgets('renders inside the host Scaffold without a nested one', (tester) async {
    await pump(tester);
    expect(find.byType(Scaffold), findsOneWidget);
  });

  testWidgets('first site is preselected and save creates the draft for it', (tester) async {
    await pump(tester);
    expect(find.text('North Tower'), findsOneWidget);

    await tester.enterText(amountField(), '1500');
    await tester.tap(find.text(l10n.certificateSaveDraft));
    await tester.pumpAndSettle();

    verify(
      () => certs.createDraft(
        siteId: 's1',
        certificateDate: any(named: 'certificateDate'),
        amount: '1500',
        notes: null,
      ),
    ).called(1);
    expect(find.text(l10n.certificateDraftSaved), findsOneWidget);
  });

  testWidgets('editing the amount auto-saves after the quiet period', (tester) async {
    await pump(tester);

    await tester.enterText(amountField(), '٧٧');
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();

    verify(
      () => certs.createDraft(
        siteId: 's1',
        certificateDate: any(named: 'certificateDate'),
        amount: '77',
        notes: null,
      ),
    ).called(1);
  });

  testWidgets('an invalid amount shows an inline error and is not saved', (tester) async {
    await pump(tester);

    await tester.enterText(amountField(), '12.345');
    await tester.tap(find.text(l10n.certificateSaveDraft));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();

    expect(find.text(l10n.certificateAmountInvalid), findsOneWidget);
    verifyNever(
      () => certs.createDraft(
        siteId: any(named: 'siteId'),
        certificateDate: any(named: 'certificateDate'),
        amount: any(named: 'amount'),
        notes: any(named: 'notes'),
      ),
    );
  });

  testWidgets('the status is shown with its Arabic label', (tester) async {
    final cubit = await pump(tester);
    await openExisting(tester, cubit, _cert(status: CertificateStatus.returned));

    expect(find.textContaining(l10n.statusReturned), findsOneWidget);
    expect(find.textContaining('returned'), findsNothing);
    expect(find.text(l10n.attachmentKindInitial), findsOneWidget);
  });

  testWidgets('a draft offers no delete and no attachment removal (Q21)', (tester) async {
    final cubit = await pump(tester);
    await openExisting(tester, cubit, _cert());

    expect(find.text(l10n.certificateDelete), findsNothing);
    expect(find.byTooltip(l10n.attachmentRemove), findsNothing);
    verifyNever(() => certs.delete(any()));
    verifyNever(() => certs.removeAttachment(any()));
  });

  testWidgets('a certificate under review is read-only', (tester) async {
    final cubit = await pump(tester);
    await openExisting(tester, cubit, _cert(status: CertificateStatus.inReview));

    expect(find.text(l10n.certificateDelete), findsNothing);
    expect(find.byTooltip(l10n.attachmentRemove), findsNothing);
    final field = tester.widget<TextField>(
      find.descendant(of: amountField(), matching: find.byType(TextField)),
    );
    expect(field.readOnly, isTrue);
    expect(find.text('1500'), findsOneWidget);
  });

  testWidgets('no status offers a delete or a remove action (Q21)', (tester) async {
    final cubit = await pump(tester);
    for (final status in CertificateStatus.values) {
      await openExisting(tester, cubit, _cert(status: status), [_att, _signed]);

      expect(find.text('signed.pdf'), findsOneWidget, reason: '$status');
      expect(find.byTooltip(l10n.attachmentRemove), findsNothing, reason: '$status');
      expect(find.text(l10n.certificateDelete), findsNothing, reason: '$status');
    }
  });

  testWidgets('retrying the signed copy finalizes without a second upload', (tester) async {
    final cubit = await pump(tester);
    await openExisting(
      tester,
      cubit,
      _cert(status: CertificateStatus.awaitingSignature),
      [_att, _signed],
    );
    when(
      () => certs.finalize(
        certificateId: any(named: 'certificateId'),
        actorId: any(named: 'actorId'),
      ),
    ).thenAnswer((_) async => Right(_cert(status: CertificateStatus.approved)));

    await tester.scrollUntilVisible(
      find.text(l10n.certificateSignedCopy),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.certificateSignedCopy));
    await tester.pumpAndSettle();

    verify(() => certs.finalize(certificateId: 'c1', actorId: 'u1')).called(1);
  });

  testWidgets('a signed copy from an earlier round does not skip the upload', (tester) async {
    final picker = _CancelPicker();
    FilePicker.platform = picker;
    final cubit = await pump(tester);
    final old = _signed.copyWith(uploadedAt: DateTime.utc(2026, 2));
    await openExisting(
      tester,
      cubit,
      _cert(status: CertificateStatus.awaitingSignature),
      [_att, old],
    );
    when(
      () => certs.finalize(
        certificateId: any(named: 'certificateId'),
        actorId: any(named: 'actorId'),
      ),
    ).thenAnswer((_) async => Right(_cert(status: CertificateStatus.approved)));

    await tester.scrollUntilVisible(
      find.text(l10n.certificateSignedCopy),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.certificateSignedCopy));
    await tester.pumpAndSettle();

    expect(picker.calls, 1);
    verifyNever(
      () => certs.finalize(
        certificateId: any(named: 'certificateId'),
        actorId: any(named: 'actorId'),
      ),
    );
  });

  testWidgets('clearing the open certificate empties the form (C1)', (tester) async {
    final cubit = await pump(tester);
    await openExisting(tester, cubit, _cert());
    expect(find.text('1500'), findsOneWidget);

    cubit.newCertificate();
    await tester.pumpAndSettle();

    expect(find.text('1500'), findsNothing);
    expect(find.text(l10n.certificateDelete), findsNothing);
  });

  group('period and declared total', () {
    void stubCreate() => when(
      () => certs.createDraft(
        siteId: any(named: 'siteId'),
        certificateDate: any(named: 'certificateDate'),
        amount: any(named: 'amount'),
        notes: any(named: 'notes'),
        declaredTestsTotal: any(named: 'declaredTestsTotal'),
      ),
    ).thenAnswer((_) async => Right(_cert()));

    void stubUpdate() => when(
      () => certs.updateDraft(
        any(),
        certificateDate: any(named: 'certificateDate'),
        amount: any(named: 'amount'),
        notes: any(named: 'notes'),
        declaredTestsTotal: any(named: 'declaredTestsTotal'),
      ),
    ).thenAnswer((_) async => Right(_cert()));

    Finder declaredField() => find.widgetWithText(TextFormField, l10n.declaredTestsTotalLabel);

    Future<void> saveDraft(WidgetTester tester) async {
      stubUpdate();
      await tester.ensureVisible(find.text(l10n.certificateSaveDraft));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.certificateSaveDraft));
      await tester.pumpAndSettle();
    }

    testWidgets('the period is picked, not a date', (tester) async {
      await pump(tester);

      expect(find.byType(PeriodPicker), findsOneWidget);
      expect(find.text(l10n.certificateDate), findsNothing);
      expect(find.byIcon(Icons.calendar_today), findsNothing);
    });

    testWidgets('a save stores the canonical day of the picked period', (tester) async {
      stubCreate();
      await pump(tester);
      await tester.enterText(amountField(), '1500');

      await saveDraft(tester);

      verify(
        () => certs.createDraft(
          siteId: 's1',
          certificateDate: canonicalPeriodDate(recentPeriods(DateTime.now()).first),
          amount: '1500',
          notes: null,
          declaredTestsTotal: null,
        ),
      ).called(1);
    });

    testWidgets('an opened certificate selects its own period', (tester) async {
      final cubit = await pump(tester);
      await openExisting(tester, cubit, _cert());

      expect(find.text('١ : ١٥ مارس 2026'), findsOneWidget);
    });

    testWidgets('the declared total sits beside the system figure', (tester) async {
      await pump(tester);

      expect(declaredField(), findsOneWidget);
      expect(find.textContaining(l10n.computedBySystemLabel), findsOneWidget);
      expect(find.text('1,000.00'), findsOneWidget);
    });

    testWidgets('a declared total that differs warns and the draft still saves', (tester) async {
      stubCreate();
      await pump(tester);
      await tester.enterText(amountField(), '1500');
      await tester.enterText(declaredField(), '1025');
      await tester.pumpAndSettle();

      expect(find.text(l10n.declaredVarianceHint('25.00')), findsOneWidget);
      await saveDraft(tester);

      verify(
        () => certs.createDraft(
          siteId: 's1',
          certificateDate: any(named: 'certificateDate'),
          amount: '1500',
          notes: null,
          declaredTestsTotal: '1025',
        ),
      ).called(1);
    });

    testWidgets('an unreadable declared total warns and the draft saves without it', (
      tester,
    ) async {
      stubCreate();
      await pump(tester);
      await tester.enterText(amountField(), '1500');
      await tester.enterText(declaredField(), '1,025');
      await tester.pumpAndSettle();

      expect(find.text(l10n.declaredFigureUnreadableHint), findsOneWidget);
      await saveDraft(tester);

      verify(
        () => certs.createDraft(
          siteId: 's1',
          certificateDate: any(named: 'certificateDate'),
          amount: '1500',
          notes: null,
          declaredTestsTotal: null,
        ),
      ).called(1);
    });

    testWidgets('a duplicate is reported as a file already on record (Review Focus 4)', (
      tester,
    ) async {
      when(
        () => certs.createDraft(
          siteId: any(named: 'siteId'),
          certificateDate: any(named: 'certificateDate'),
          amount: any(named: 'amount'),
          notes: any(named: 'notes'),
          declaredTestsTotal: any(named: 'declaredTestsTotal'),
        ),
      ).thenAnswer((_) async => const Left(DuplicateFailure()));
      await pump(tester);
      await tester.enterText(amountField(), '1500');

      await saveDraft(tester);

      expect(find.text(l10n.attachmentDuplicate), findsOneWidget);
      expect(find.text(l10n.errorDuplicate), findsNothing);
    });
  });
}
