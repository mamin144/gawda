import 'package:freezed_annotation/freezed_annotation.dart';

part 'site_cumulative_total.freezed.dart';

/// One site's cumulative financial quality figures, as
/// `public.site_cumulative_totals` returns them.
///
/// Every money field carries the exact decimal text the database produced:
/// money is never held in a `double` (AGENTS.md), and the totals are summed in
/// PostgreSQL, never here.
///
/// [testsTotal] is the workbook's `CF` (`D + E + BX`), [collectedTotal] its
/// `CG` (`D + E + BY + BZ + CA`), and [remaining] their signed difference.
@freezed
abstract class SiteCumulativeTotal with _$SiteCumulativeTotal {
  const factory SiteCumulativeTotal({
    required String siteId,
    required String siteCode,
    required String siteName,

    /// `D + E`: the historically closed portion, tested and paid.
    required String openingSettled,

    /// `F`: the unsettled old remainder, shown but excluded from the totals.
    required String openingUnsettled,

    /// Approved certificate amounts dated after the site's cutoff.
    required String testsSinceCutoff,

    /// In review, returned and awaiting signature — on its way, not counted.
    required String testsPending,

    /// Receipts in the counting buckets, dated after the cutoff.
    required String collectedSinceCutoff,
    required String testsTotal,
    required String collectedTotal,
    required String remaining,
  }) = _SiteCumulativeTotal;

  const SiteCumulativeTotal._();

  /// The site was paid more than it was tested for.
  ///
  /// The remainder stays signed instead of being clamped to zero, so this is
  /// marked in the UI rather than hidden: hiding it by hand is how the
  /// workbook's 33,539.37 discrepancy arose.
  bool get isOverpaid => remaining.startsWith('-');
}
