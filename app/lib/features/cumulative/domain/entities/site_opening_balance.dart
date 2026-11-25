import 'package:freezed_annotation/freezed_annotation.dart';

part 'site_opening_balance.freezed.dart';

/// A site's pre-app history: the workbook's `C`, `D` and `E` with the date they
/// stop at.
///
/// The cumulative functions count only certificates and receipts dated after
/// [cutoffDate], so loading history can never double-count. A site with no
/// opening balance has no cutoff and no history: everything counts.
///
/// `F` (`worksToCutoff - settledFirst - settledSecond`) is derived by the
/// database, never stored here.
@freezed
abstract class SiteOpeningBalance with _$SiteOpeningBalance {
  const factory SiteOpeningBalance({
    required String siteId,
    required DateTime cutoffDate,

    /// `C`: works from project start to the cutoff.
    required String worksToCutoff,

    /// `D`: settled to balance budget 1.
    required String settledFirst,

    /// `E`: settled at the second balance.
    required String settledSecond,
    String? sourceNote,
  }) = _SiteOpeningBalance;
}
