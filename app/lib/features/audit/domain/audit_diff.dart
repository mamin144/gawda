import 'dart:convert';

/// One field whose value differs between two audit snapshots.
///
/// [before] and [after] are display strings: `null` means the field was absent
/// from that snapshot (or held `null`). Values are compared and rendered in
/// their string form so nested JSON is never traversed.
typedef FieldChange = ({String field, String? before, String? after});

/// The changed fields between [before] and [after], sorted by field name.
///
/// Both snapshots come from `audit_logs.before` / `audit_logs.after` (jsonb),
/// so they hold arbitrary JSON. A null snapshot contributes no fields; a field
/// present on only one side yields a change with the other side `null`.
List<FieldChange> changedFields(
  Map<String, dynamic>? before,
  Map<String, dynamic>? after,
) {
  final fields = <String>{...?before?.keys, ...?after?.keys}.toList()..sort();
  final changes = <FieldChange>[];
  for (final field in fields) {
    final oldValue = _stringify(before?[field]);
    final newValue = _stringify(after?[field]);
    if (oldValue != newValue) {
      changes.add((field: field, before: oldValue, after: newValue));
    }
  }
  return changes;
}

/// Renders one JSON value for display. Strings stay bare; numbers and booleans
/// use `toString`; everything else (maps, lists) is encoded as compact JSON.
String? _stringify(Object? value) {
  if (value == null) {
    return null;
  }
  if (value is String) {
    return value;
  }
  if (value is num || value is bool) {
    return value.toString();
  }
  return jsonEncode(value);
}
