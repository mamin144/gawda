import '../../certificates/domain/certificate_files.dart';

/// Canonical text for a collection receipt's `numeric(18,2)` amount, or null
/// when [input] is not a decimal with at most two places.
///
/// Unlike a certificate amount, a receipt may be negative: a returned receipt
/// is recorded as a negative row. The magnitude goes through
/// [normalizeAmount], so Arabic-Indic digits and the Arabic decimal separator
/// are accepted here too.
String? normalizeSignedAmount(String input) {
  final trimmed = input.trim();
  final negative = trimmed.startsWith('-') || trimmed.startsWith('\u2212');
  final magnitude = normalizeAmount(negative ? trimmed.substring(1) : trimmed);
  if (magnitude == null) return null;
  return negative ? '-$magnitude' : magnitude;
}

final _zeroPattern = RegExp(r'^-?0+(\.0+)?$');

/// Whether [amount] is zero, whatever its spelling (`0`, `0.00`, `-0.0`).
///
/// The database rejects a zero receipt (`amount <> 0`); this is the same rule
/// on the client, so an empty row never leaves the device.
bool isZeroAmount(String amount) => _zeroPattern.hasMatch(amount.trim());
