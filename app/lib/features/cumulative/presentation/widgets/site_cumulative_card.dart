import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_status_colors.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/site_cumulative_total.dart';
import '../../domain/repositories/cumulative_repository.dart';
import '../bloc/cumulative_dashboard_cubit.dart';
import 'money_text.dart';

/// The site user's own cumulative financial quality figures, for the site
/// dashboard.
///
/// Reads through [CumulativeDashboardCubit] with no site argument: RLS decides
/// which sites answer, so the app never passes a filter that could disagree
/// with what the caller is allowed to see.
class SiteCumulativeCard extends StatelessWidget {
  const SiteCumulativeCard({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => CumulativeDashboardCubit(context.read<CumulativeRepository>())..load(),
    child: const _SiteCumulativeView(),
  );
}

class _SiteCumulativeView extends StatelessWidget {
  const _SiteCumulativeView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final l10n = AppLocalizations.of(context);

    return Card(
      child: Padding(
        padding: EdgeInsets.all(spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.cumulativeTitle, style: theme.textTheme.titleMedium),
            SizedBox(height: spacing.md),
            BlocBuilder<CumulativeDashboardCubit, CumulativeState>(
              builder: (context, state) => switch (state) {
                CumulativeInitial() || CumulativeLoading() => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: LoadingView(),
                ),
                CumulativeFailed(:final failure) => ErrorView(
                  message: failureMessage(failure, l10n),
                  onRetry: context.read<CumulativeDashboardCubit>().load,
                ),
                // Every visible site gets its own block: a site user mapped to
                // more than one site would otherwise read one site's figures as
                // if they were all of them.
                CumulativeLoaded(:final rows) =>
                  rows.isEmpty
                      ? Text(l10n.emptyDefault)
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final row in rows) _SiteBlock(row: row),
                          ],
                        ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SiteBlock extends StatelessWidget {
  const _SiteBlock({required this.row});

  final SiteCumulativeTotal row;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final statusColors = theme.extension<AppStatusColors>()!;
    final l10n = AppLocalizations.of(context);

    return Padding(
      key: ValueKey('site-cumulative-${row.siteId}'),
      padding: EdgeInsets.only(bottom: spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(row.siteCode, style: theme.textTheme.labelLarge),
              SizedBox(width: spacing.sm),
              Expanded(child: Text(row.siteName, style: theme.textTheme.bodyMedium)),
              if (row.isOverpaid)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: spacing.sm, vertical: spacing.xs),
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
          SizedBox(height: spacing.sm),
          Wrap(
            spacing: spacing.xl,
            runSpacing: spacing.sm,
            children: [
              _Figure(label: l10n.totalTests, amount: row.testsTotal),
              _Figure(label: l10n.totalCollected, amount: row.collectedTotal),
              _Figure(label: l10n.totalRemaining, amount: row.remaining),
            ],
          ),
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.amount});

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
        MoneyText(amount, style: theme.textTheme.titleMedium),
      ],
    );
  }
}
