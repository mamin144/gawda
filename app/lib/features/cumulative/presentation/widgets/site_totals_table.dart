import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_status_colors.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/site_cumulative_total.dart';
import 'money_text.dart';

/// One card per site: the same three figures as the header, for that site
/// alone, plus the old balance it carries and the amount still in review.
///
/// A card, not a `DataTable`: the figures have to stay readable on the phone a
/// site user holds, and a table of nine money columns does not.
class SiteTotalsTable extends StatelessWidget {
  const SiteTotalsTable({super.key, required this.rows, this.onSiteTap});

  final List<SiteCumulativeTotal> rows;
  final void Function(SiteCumulativeTotal row)? onSiteTap;

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppSpacing>()!;
    return ListView.separated(
      // The dashboard around this list is the scroller, so the list lays out
      // at its natural height instead of nesting a second scroll view.
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: rows.length,
      separatorBuilder: (context, index) => SizedBox(height: spacing.sm),
      itemBuilder: (context, index) {
        final row = rows[index];
        return _SiteCard(row: row, onTap: onSiteTap == null ? null : () => onSiteTap!(row));
      },
    );
  }
}

class _SiteCard extends StatelessWidget {
  const _SiteCard({required this.row, this.onTap});

  final SiteCumulativeTotal row;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final statusColors = theme.extension<AppStatusColors>()!;
    final l10n = AppLocalizations.of(context);

    return Card(
      key: ValueKey('cumulative-row-${row.siteId}'),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(row.siteCode, style: theme.textTheme.labelLarge),
                  SizedBox(width: spacing.sm),
                  Expanded(child: Text(row.siteName, style: theme.textTheme.titleMedium)),
                  if (row.isOverpaid)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: spacing.sm,
                        vertical: spacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: statusColors.needsReviewContainer,
                        borderRadius: BorderRadius.circular(spacing.sm),
                      ),
                      child: Text(
                        l10n.overpaidMarker,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: statusColors.needsReviewOnContainer,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: spacing.md),
              Wrap(
                spacing: spacing.xl,
                runSpacing: spacing.sm,
                children: [
                  _Cell(label: l10n.totalTests, amount: row.testsTotal),
                  _Cell(label: l10n.totalCollected, amount: row.collectedTotal),
                  _Cell(label: l10n.totalRemaining, amount: row.remaining),
                  _Cell(label: l10n.pendingTests, amount: row.testsPending),
                  _Cell(label: l10n.openingSettled, amount: row.openingSettled),
                  _Cell(label: l10n.openingUnsettled, amount: row.openingUnsettled),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.label, required this.amount});

  final String label;
  final String amount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        MoneyText(amount, style: theme.textTheme.titleSmall),
      ],
    );
  }
}
