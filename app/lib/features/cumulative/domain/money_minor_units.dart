/// Exact comparison of the workbook's money strings, without `double`.
///
/// The input is an amount already normalized by `normalizeAmount`
/// (`\d+(\.\d{1,2})?`), so the conversion to integer minor units is lossless
/// and two sums can be compared the way PostgreSQL compares `numeric(18,2)`.
int amountToMinorUnits(String normalized) {
  final parts = normalized.split('.');
  final fraction = parts.length == 2 ? parts[1].padRight(2, '0') : '00';
  return int.parse(parts[0]) * 100 + int.parse(fraction);
}

/// Matches exactly the shape PostgreSQL produces for `numeric(18,2)`, with an
/// optional sign: the remaining figure is signed when a site was overpaid.
final RegExp _signedDecimal = RegExp(r'^-?\d+(\.\d{1,2})?$');

/// Exact conversion of a signed money string to integer minor units.
///
/// [amountToMinorUnits] cannot read the leading minus of an overpaid
/// remainder, and the charts have to place that figure on a scale. Anything
/// that is not a plain signed decimal throws instead of being coerced: a chart
/// that silently plots a misread figure is worse than one that fails loudly.
int amountToSignedMinorUnits(String amount) {
  final trimmed = amount.trim();
  if (!_signedDecimal.hasMatch(trimmed)) {
    throw FormatException('Not an exact decimal amount', amount);
  }
  final negative = trimmed.startsWith('-');
  final magnitude = amountToMinorUnits(negative ? trimmed.substring(1) : trimmed);
  return negative ? -magnitude : magnitude;
}

/// The collected share of the tested total, as a whole percent, or `null` when
/// there is no tested total to take a share of.
///
/// Integer arithmetic throughout — rounding half up — because no money figure
/// in this project passes through a `double`, not even one that is only drawn.
/// The result is deliberately not clamped: a site that was paid more than it
/// was tested for reads above a hundred, which is the signal the owner needs,
/// not a bar quietly pinned at full.
int? collectionPercent({required int collectedMinor, required int testsMinor}) {
  if (testsMinor <= 0) return null;
  return (collectedMinor * 200 + testsMinor) ~/ (testsMinor * 2);
}

/// Signed piastres back to exact decimal text: 2500 is `25.00`, -5 is
/// `-0.05`. The inverse of [amountToSignedMinorUnits], integer arithmetic only.
String minorUnitsToAmount(int minor) {
  final negative = minor < 0;
  final magnitude = negative ? -minor : minor;
  final fraction = (magnitude % 100).toString().padLeft(2, '0');
  return '${negative ? '-' : ''}${magnitude ~/ 100}.$fraction';
}
