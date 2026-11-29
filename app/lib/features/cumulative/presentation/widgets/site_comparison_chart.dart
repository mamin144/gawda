import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_status_colors.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/site_cumulative_total.dart';
import '../../domain/money_minor_units.dart';
import 'money_text.dart';

/// The sites ranked by what is still owed, each as one bar.
///
/// A bar is the whole tested total, filled to the share that was collected, so
/// all three of the owner's figures are in one shape: the bar's length is
/// `CF`, the filled part is `CG`, the empty part is the remainder. The figures
/// themselves stay as text beside the bar and in the bar's own announcement,
/// so nothing here is carried by length or colour alone.
class SiteComparisonChart extends StatelessWidget {
  const SiteComparisonChart({super.key, required this.rows, this.maxRows = 5});

  final List<SiteCumulativeTotal> rows;

  /// A chart the owner can read at a glance, not the whole table again — the
  /// full list of sites is right below it.
  final int maxRows;

  @override
  Widget build(BuildContext context) {
    final ranked = _rank(rows).take(maxRows).toList();
    if (ranked.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final l10n = AppLocalizations.of(context);

    // Bars are measured against the largest tested total on the chart, so the
    // lengths compare with one another rather than with the widget's width.
    final scale = ranked
        .map((entry) => entry.testsMinor ?? 0)
        .fold<int>(0, (a, b) => a > b ? a : b);

    return Card(
      child: Padding(
        padding: EdgeInsets.all(spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.topRemainingTitle, style: theme.textTheme.titleMedium),
            SizedBox(height: spacing.md),
            for (final entry in ranked) ...[
              _SiteBar(
                key: ValueKey('comparison-bar-${entry.row.siteId}'),
                entry: entry,
                scale: scale,
              ),
              SizedBox(height: spacing.md),
            ],
          ],
        ),
      ),
    );
  }
}

/// One site's figures already read into integer minor units, with `null` for
/// any the database could not have produced.
class _RankedSite {
  const _RankedSite(this.row, {this.testsMinor, this.collectedMinor, this.remainingMinor});

  final SiteCumulativeTotal row;
  final int? testsMinor;
  final int? collectedMinor;
  final int? remainingMinor;
}

int? _minorOrNull(String amount) {
  try {
    return amountToSignedMinorUnits(amount);
  } on FormatException {
    return null;
  }
}

/// Most owed first. A row with an unreadable figure keeps its place on the
/// chart but sinks to the bottom: it is never silently dropped.
List<_RankedSite> _rank(List<SiteCumulativeTotal> rows) {
  final ranked = rows
      .map(
        (row) => _RankedSite(
          row,
          testsMinor: _minorOrNull(row.testsTotal),
          collectedMinor: _minorOrNull(row.collectedTotal),
          remainingMinor: _minorOrNull(row.remaining),
        ),
      )
      .toList();
  ranked.sort((a, b) {
    final left = a.remainingMinor;
    final right = b.remainingMinor;
    if (left == null && right == null) return 0;
    if (left == null) return 1;
    if (right == null) return -1;
    return right.compareTo(left);
  });
  return ranked;
}

class _SiteBar extends StatelessWidget {
  const _SiteBar({super.key, required this.entry, required this.scale});

  final _RankedSite entry;

  /// The largest tested total on the chart, in minor units.
  final int scale;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final statusColors = theme.extension<AppStatusColors>()!;
    final l10n = AppLocalizations.of(context);
    final row = entry.row;
    final overpaid = (entry.remainingMinor ?? 0) < 0;

    return Semantics(
      container: true,
      label: l10n.chartSiteSemantics(
        row.siteName,
        row.testsTotal,
        row.collectedTotal,
        row.remaining,
      ),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    row.siteName,
                    style: theme.textTheme.labelLarge,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(width: spacing.sm),
                MoneyText(row.remaining, style: theme.textTheme.titleSmall),
                if (overpaid) ...[
                  SizedBox(width: spacing.sm),
                  Text(
                    l10n.overpaidMarker,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: statusColors.needsReviewOnContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
            SizedBox(height: spacing.xs),
            LayoutBuilder(
              builder: (context, constraints) {
                final tests = entry.testsMinor ?? 0;
                final collected = entry.collectedMinor ?? 0;
                final barWidth = scale <= 0 || tests <= 0
                    ? 0.0
                    : constraints.maxWidth * (tests / scale).clamp(0.0, 1.0);
                final fillWidth = tests <= 0 ? 0.0 : barWidth * (collected / tests).clamp(0.0, 1.0);
                return SizedBox(
                  height: 14,
                  width: constraints.maxWidth,
                  child: Stack(
                    children: [
                      // The remainder: the part of the bar left unfilled.
                      Container(
                        width: barWidth,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(7),
                          border: Border.all(color: theme.colorScheme.outlineVariant),
                        ),
                      ),
                      Container(
                        width: fillWidth,
                        decoration: BoxDecoration(
                          color: overpaid
                              ? statusColors.needsReviewOnContainer
                              : theme.colorScheme.primary,
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
