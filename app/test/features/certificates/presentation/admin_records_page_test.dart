import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gawda_app/core/csv/csv_exporter.dart';
import 'package:gawda_app/features/certificates/domain/certificate_periods.dart';
import 'package:gawda_app/features/certificates/domain/entities/certificate.dart';
import 'package:gawda_app/features/certificates/domain/entities/certificate_status.dart';
import 'package:gawda_app/features/certificates/domain/repositories/certificates_repository.dart';
import 'package:gawda_app/features/certificates/presentation/certificate_labels.dart';
import 'package:gawda_app/features/certificates/presentation/pages/admin_records_page.dart';
import 'package:gawda_app/features/certificates/presentation/widgets/certificate_filter_bar.dart';
import 'package:gawda_app/features/sites/domain/entities/site.dart';
import 'package:gawda_app/features/sites/domain/repositories/sites_repository.dart';
import 'package:gawda_app/l10n/gen/app_localizations_ar.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fake_csv_exporter.dart';
import '../../../helpers/localized_app.dart';

class MockCertificatesRepository extends Mock implements CertificatesRepository {}

class MockSitesRepository extends Mock implements SitesRepository {}

/// One `listAll` call as the page made it.
typedef ListAllCall = ({
  List<String>? siteIds,
  int? year,
  int? month,
  int? half,
  CertificateStatus? status,
  int offset,
});

void main() {
  late MockCertificatesRepository certs;
  late MockSitesRepository sites;
  late List<ListAllCall> calls;
  late List<Certificate> serverRecords;
  final l10n = AppLocalizationsAr();

  // Fixed clock: the current period is 2026-11 half 2.
  final now = DateTime(2026, 11, 25);

  const alpha = Site(id: 's1', code: 'A-1', name: 'برج الشمال', isActive: true);
  const beta = Site(id: 's2', code: 'B-2', name: 'مستودع الجنوب', isActive: true);

  Certificate certificate({
    required String id,
    required String siteId,
    CertificateStatus status = CertificateStatus.inReview,
    int half = 1,
  }) => Certificate(
    id: id,
    siteId: siteId,
    certificateDate: DateTime.utc(2026, 11, 10),
    periodYear: 2026,
    periodMonth: 11,
    periodHalf: half,
    amount: '1250.50',
    status: status,
    createdBy: 'u1',
    submittedAt: DateTime.utc(2026, 11, 11),
    createdAt: DateTime.utc(2026, 11, 10),
    updatedAt: DateTime.utc(2026, 11, 11),
  );

  final fromAlpha = certificate(id: 'c1', siteId: 's1');
  final fromBeta = certificate(id: 'c2', siteId: 's2', status: CertificateStatus.returned);

  String siteOption(Site site) => '${site.code} — ${site.name}';

  setUpAll(() {
    registerFallbackValue(<String>[]);
    registerFallbackValue(CertificateSort.newestByDate);
  });

  setUp(() {
    certs = MockCertificatesRepository();
    sites = MockSitesRepository();
    calls = [];
    serverRecords = [fromAlpha, fromBeta];

    when(() => sites.list()).thenAnswer((_) async => const Right([alpha, beta]));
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
      final siteIds = invocation.namedArguments[#siteIds] as List<String>?;
      final status = invocation.namedArguments[#status] as CertificateStatus?;
      final offset = invocation.namedArguments[#offset] as int;
      calls.add((
        siteIds: siteIds,
        year: invocation.namedArguments[#year] as int?,
        month: invocation.namedArguments[#month] as int?,
        half: invocation.namedArguments[#half] as int?,
        status: status,
        offset: offset,
      ));
      final matching = serverRecords
          .where((record) => siteIds == null || siteIds.contains(record.siteId))
          .where((record) => status == null || record.status == status)
          .toList();
      return Right(matching.skip(offset).toList());
    });
  });

  Future<void> pumpPage(WidgetTester tester, {Size? size, CsvExporter? exporter}) async {
    if (size != null) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<CertificatesRepository>.value(value: certs),
          RepositoryProvider<SitesRepository>.value(value: sites),
        ],
        child: wrapLocalized(
          Scaffold(
            body: AdminRecordsPage(now: now, exporter: exporter ?? FakeCsvExporter()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> search(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
  }

  Future<void> pick(WidgetTester tester, Key dropdown, String option) async {
    await tester.tap(find.byKey(dropdown));
    await tester.pumpAndSettle();
    await tester.tap(find.text(option).last);
    await tester.pumpAndSettle();
  }

  testWidgets('lists certificates from every site with their site code', (tester) async {
    await pumpPage(tester);

    expect(find.text(l10n.adminRecordsTitle), findsOneWidget);
    expect(find.text(alpha.code), findsOneWidget);
    expect(find.text(beta.code), findsOneWidget);
    expect(find.text(fromAlpha.amount), findsNWidgets(2));
  });

  testWidgets('typing a site code narrows the query to that site', (tester) async {
    await pumpPage(tester);

    await search(tester, 'a-1');

    expect(calls.last.siteIds, ['s1']);
    expect(find.text(alpha.code), findsOneWidget);
    expect(find.text(beta.code), findsNothing);
  });

  testWidgets('typing a site name narrows the query to that site', (tester) async {
    await pumpPage(tester);

    await search(tester, 'الجنوب');

    expect(calls.last.siteIds, ['s2']);
    expect(find.text(beta.code), findsOneWidget);
    expect(find.text(alpha.code), findsNothing);
  });

  testWidgets('the three dropdowns query with the chosen site, period and status', (tester) async {
    await pumpPage(tester);

    await pick(tester, kSiteFilterKey, siteOption(alpha));
    expect(calls.last.siteIds, ['s1']);

    final currentPeriod = periodLabel(2026, 11, 2, l10n);
    await pick(tester, kPeriodFilterKey, currentPeriod);
    expect(calls.last.year, 2026);
    expect(calls.last.month, 11);
    expect(calls.last.half, 2);

    await pick(tester, kStatusFilterKey, certificateStatusLabel(CertificateStatus.approved, l10n));
    expect(calls.last.status, CertificateStatus.approved);

    // The earlier choices are still applied.
    expect(calls.last.siteIds, ['s1']);
    expect(calls.last.half, 2);
  });

  testWidgets('clearing the filters resets site, period, status and search', (tester) async {
    await pumpPage(tester);

    await pick(tester, kSiteFilterKey, siteOption(alpha));
    await pick(tester, kPeriodFilterKey, periodLabel(2026, 11, 2, l10n));
    await pick(tester, kStatusFilterKey, certificateStatusLabel(CertificateStatus.approved, l10n));
    await search(tester, 'الشمال');
    expect(calls.last.siteIds, ['s1']);

    await tester.tap(find.text(l10n.filtersClear));
    await tester.pumpAndSettle();

    final last = calls.last;
    expect(last.siteIds, isNull);
    expect(last.year, isNull);
    expect(last.month, isNull);
    expect(last.half, isNull);
    expect(last.status, isNull);
    expect(tester.widget<TextField>(find.byType(TextField)).controller?.text ?? '', isEmpty);
  });

  testWidgets('the empty state says there are no records when nothing is filtered', (
    tester,
  ) async {
    serverRecords = [];

    await pumpPage(tester);

    expect(find.text(l10n.recordsEmpty), findsOneWidget);
    expect(find.text(l10n.recordsEmptySearch), findsNothing);
  });

  testWidgets('the empty state distinguishes a search that matched no site', (tester) async {
    await pumpPage(tester);

    await search(tester, 'ZZZ');

    expect(find.text(l10n.recordsEmptySearch), findsOneWidget);
    expect(find.text(l10n.recordsEmpty), findsNothing);
  });

  testWidgets('load more appears only while a full page implies more records', (tester) async {
    serverRecords = [
      for (var i = 0; i < 100; i++) certificate(id: 'c$i', siteId: 's1'),
    ];

    await pumpPage(tester);
    await tester.dragUntilVisible(
      find.text(l10n.loadMore),
      find.byType(ListView),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.loadMore), findsOneWidget);

    serverRecords = [
      ...serverRecords,
      certificate(id: 'c100', siteId: 's1'),
    ];
    await tester.tap(find.text(l10n.loadMore));
    await tester.pumpAndSettle();

    expect(calls.last.offset, 100);
    expect(find.text(l10n.loadMore), findsNothing);
  });

  testWidgets('no load more while the first page was short', (tester) async {
    await pumpPage(tester);

    expect(find.text(l10n.loadMore), findsNothing);
  });

  testWidgets('lays out without overflow at 360 px', (tester) async {
    await pumpPage(tester, size: const Size(360, 640));

    expect(tester.takeException(), isNull);
    expect(find.text(l10n.adminRecordsTitle), findsOneWidget);
  });

  testWidgets('exports the listed certificates as a CSV', (tester) async {
    final exporter = FakeCsvExporter();
    await pumpPage(tester, exporter: exporter);

    await tester.tap(find.text(l10n.exportCsv));
    await tester.pumpAndSettle();

    final lines = exporter.csv!.split('\r\n');
    expect(lines.first, startsWith(l10n.siteNameLabel));
    expect(lines.length, greaterThan(2));
    expect(find.text(l10n.exportSaved), findsOneWidget);
  });
}
