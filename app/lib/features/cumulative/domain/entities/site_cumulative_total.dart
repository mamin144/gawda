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
///
/// The owner asked to see the cumulative tests figure twice, once counting the
/// certificates still under review and once without them, so
/// [testsTotalInclusive] and [remainingInclusive] carry the inclusive pair
/// beside the official one. Both come from the database, never from arithmetic
/// on these strings.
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

    /// [testsTotal] plus [testsPending]: the owner's inclusive figure.
    required String testsTotalInclusive,

    /// [testsTotalInclusive] minus [collectedTotal], signed, never clamped.
    required String remainingInclusive,
  }) = _SiteCumulativeTotal;

  const SiteCumulativeTotal._();

  /// The site was paid more than it was tested for.
  ///
  /// The remainder stays signed instead of being clamped to zero, so this is
  /// marked in the UI rather than hidden: hiding it by hand is how the
  /// workbook's 33,539.37 discrepancy arose.
  bool get isOverpaid => remaining.startsWith('-');
}
