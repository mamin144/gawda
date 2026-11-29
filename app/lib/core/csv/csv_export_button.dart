import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../error/failure_mapper.dart';
import '../error/failure_message.dart';
import 'csv.dart';
import 'csv_exporter.dart';

/// "تصدير CSV": encodes the rows [build] returns and hands them to [exporter].
///
/// The outcome is always said in words and never leaves a spinner: saved,
/// cancelled (neutral - the user chose it), or the mapped failure.
class CsvExportButton extends StatefulWidget {
  const CsvExportButton({
    super.key,
    required this.fileName,
    required this.build,
    this.exporter = const FilePickerCsvExporter(),
  });

  final String fileName;
  final ({List<String> header, List<List<String>> rows}) Function() build;
  final CsvExporter exporter;

  @override
  State<CsvExportButton> createState() => _CsvExportButtonState();
}

class _CsvExportButtonState extends State<CsvExportButton> {
  bool _busy = false;

  Future<void> _export() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    String message;
    try {
      final table = widget.build();
      final saved = await widget.exporter.save(
        fileName: widget.fileName,
        csv: encodeCsv(table.header, table.rows),
      );
      message = saved ? l10n.exportSaved : l10n.exportCancelled;
    } catch (error) {
      message = failureMessage(mapExceptionToFailure(error), l10n);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return OutlinedButton.icon(
      onPressed: _busy ? null : _export,
      icon: _busy
          ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
          : const Icon(Icons.download_outlined),
      label: Text(l10n.exportCsv),
    );
  }
}
