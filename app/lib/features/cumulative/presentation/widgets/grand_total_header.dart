import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/quality_grand_total.dart';
import 'money_text.dart';

/// The three numbers the workbook exists to produce — tested, collected,
/// remaining — over every site the caller may see, with the site count and the
/// amount still in review beside them.
class GrandTotalHeader extends StatelessWidget {
  const GrandTotalHeader({super.key, required this.total});

  final QualityGrandTotal total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final l10n = AppLocalizations.of(context);

    return Card(
      child: Padding(
        padding: EdgeInsets.all(spacing.lg),
        child: Wrap(
          spacing: spacing.xl,
          runSpacing: spacing.lg,
          children: [
            _Figure(label: l10n.totalTests, amount: total.testsTotal, emphasized: true),
            _Figure(label: l10n.totalCollected, amount: total.collectedTotal, emphasized: true),
            _Figure(
              label: total.isOverpaid ? l10n.overpaidMarker : l10n.totalRemaining,
              amount: total.remaining,
              emphasized: true,
            ),
            _Figure(label: l10n.pendingTests, amount: total.testsPending),
            _Figure(label: l10n.siteCount, amount: '${total.siteCount}'),
          ],
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.amount, this.emphasized = false});

  final String label;
  final String amount;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        SizedBox(height: spacing.xs),
        MoneyText(
          amount,
          style: (emphasized ? theme.textTheme.headlineSmall : theme.textTheme.titleMedium)
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
