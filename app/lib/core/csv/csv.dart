/// RFC 4180 CSV with CRLF line endings and no BOM (the exporter adds it).
///
/// A field is quoted when it holds a comma, a quote, CR or LF, with any quote
/// doubled. A field that a spreadsheet would read as a formula - one starting
/// with `=`, `+`, `@`, TAB or CR, or with `-` unless the whole field is a
/// plain number - is prefixed with `'` so Excel shows it as text. Site names
/// and notes are user-entered, so they cannot be trusted to be harmless; a
/// signed amount such as the remaining figure stays a number.
///
/// Every row must have exactly as many fields as [header]: a silent column
/// shift in a financial export is worse than an error.
String encodeCsv(List<String> header, List<List<String>> rows) {
  final buffer = StringBuffer()..write(_line(header));
  for (final row in rows) {
    if (row.length != header.length) {
      throw ArgumentError.value(row, 'rows', 'expected ${header.length} fields, got ${row.length}');
    }
    buffer.write(_line(row));
  }
  return buffer.toString();
}

final _plainNumber = RegExp(r'^-\d+(\.\d+)?$');

String _line(List<String> fields) => '${fields.map(_field).join(',')}\r\n';

String _field(String value) {
  final guarded = _startsAFormula(value) ? "'$value" : value;
  final needsQuotes = guarded.contains(RegExp('[",\r\n]'));
  return needsQuotes ? '"${guarded.replaceAll('"', '""')}"' : guarded;
}

bool _startsAFormula(String value) {
  if (value.isEmpty) return false;
  final first = value[0];
  if ('=+@\t\r'.contains(first)) return true;
  return first == '-' && !_plainNumber.hasMatch(value);
}
