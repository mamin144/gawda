import '../../../l10n/gen/app_localizations.dart';
import 'entities/site_cumulative_total.dart';

/// The cumulative site table as CSV rows: name, code and the five figures the
/// owner reads, verbatim as PostgreSQL produced them, in site-name order
/// (Q27). Nothing is summed or reformatted here.
({List<String> header, List<List<String>> rows}) cumulativeTotalsCsv(
  List<SiteCumulativeTotal> totals,
  AppLocalizations l10n,
) {
  final sorted = [...totals]..sort((a, b) => a.siteName.compareTo(b.siteName));
  return (
    header: [
      l10n.siteNameLabel,
      l10n.siteCodeLabel,
      l10n.totalTests,
      l10n.totalTestsInclusive,
      l10n.totalCollected,
      l10n.totalRemaining,
      l10n.totalRemainingInclusive,
    ],
    rows: [
      for (final t in sorted)
        [
          t.siteName,
          t.siteCode,
          t.testsTotal,
          t.testsTotalInclusive,
          t.collectedTotal,
          t.remaining,
          t.remainingInclusive,
        ],
    ],
  );
}
