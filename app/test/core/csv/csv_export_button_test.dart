import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gawda_app/core/csv/csv.dart';
import 'package:gawda_app/core/csv/csv_export_button.dart';
import 'package:gawda_app/l10n/gen/app_localizations_ar.dart';

import '../../helpers/fake_csv_exporter.dart';
import '../../helpers/localized_app.dart';

void main() {
  final l10n = AppLocalizationsAr();
  const header = ['الموقع', 'المبلغ'];
  const rows = [
    ['برج الشمال', '100.00'],
  ];

  Future<void> pumpButton(WidgetTester tester, FakeCsvExporter exporter) async {
    await tester.pumpWidget(
      wrapLocalized(
        Scaffold(
          body: CsvExportButton(
            fileName: 'totals.csv',
            exporter: exporter,
            build: () => (header: header, rows: rows),
          ),
        ),
      ),
    );
    await tester.tap(find.text(l10n.exportCsv));
    await tester.pumpAndSettle();
  }

  testWidgets('saves the encoded rows under the file name and says so', (tester) async {
    final exporter = FakeCsvExporter();
    await pumpButton(tester, exporter);

    expect(exporter.fileName, 'totals.csv');
    expect(exporter.csv, encodeCsv(header, rows));
    expect(find.text(l10n.exportSaved), findsOneWidget);
  });

  testWidgets('a cancelled save is a neutral message, not an error', (tester) async {
    await pumpButton(tester, FakeCsvExporter(saved: false));

    expect(find.text(l10n.exportCancelled), findsOneWidget);
    expect(find.text(l10n.exportSaved), findsNothing);
  });

  testWidgets('a failed save shows the mapped failure and no spinner', (tester) async {
    await pumpButton(tester, FakeCsvExporter(error: const SocketException('offline')));

    expect(find.text(l10n.errorNetwork), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
