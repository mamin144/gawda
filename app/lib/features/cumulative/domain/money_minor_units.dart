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
