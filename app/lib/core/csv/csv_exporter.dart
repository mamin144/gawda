import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

/// Saves a CSV for the user. Pages take this interface so tests inject a
/// fake and never touch a platform channel.
abstract interface class CsvExporter {
  /// Writes [csv] as UTF-8 with a BOM. Returns false when the user cancelled.
  Future<bool> save({required String fileName, required String csv});
}

/// The real exporter: a save dialog on web and Android through
/// `FilePicker.platform.saveFile`, which the app already depends on.
///
/// The UTF-8 BOM is what makes Excel open Arabic text correctly instead of as
/// mojibake. Not unit-tested: it is a thin platform adapter, and every caller
/// is tested against [CsvExporter] with a fake.
class FilePickerCsvExporter implements CsvExporter {
  const FilePickerCsvExporter();

  @override
  Future<bool> save({required String fileName, required String csv}) async {
    final bytes = Uint8List.fromList(utf8.encode('﻿$csv'));
    final path = await FilePicker.platform.saveFile(fileName: fileName, bytes: bytes);
    return path != null;
  }
}
