import 'package:gawda_app/core/csv/csv_exporter.dart';

/// Records what it was asked to save and answers as told.
class FakeCsvExporter implements CsvExporter {
  FakeCsvExporter({this.saved = true, this.error});

  final bool saved;
  final Object? error;
  String? fileName;
  String? csv;

  @override
  Future<bool> save({required String fileName, required String csv}) async {
    this.fileName = fileName;
    this.csv = csv;
    if (error case final error?) throw error;
    return saved;
  }
}
