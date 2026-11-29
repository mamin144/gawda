import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../certificates/presentation/pages/review_queue_page.dart' show kAdminListMaxWidth;
import '../../domain/repositories/cumulative_repository.dart';
import '../bloc/cumulative_dashboard_cubit.dart';
import '../widgets/collection_rate_ring.dart';
import '../widgets/grand_total_header.dart';
import '../widgets/site_comparison_chart.dart';
import '../widgets/site_totals_table.dart';

/// The cumulative financial quality dashboard, and the screen an approver
/// lands on: the three figures the workbook produces — everything tested for,
/// everything collected, what is still owed — across every site the caller may
/// see, then the same three per site, drawn and listed.
class CumulativeDashboardPage extends StatelessWidget {
  const CumulativeDashboardPage({super.key, this.footer});

  /// Shown under the per-site table, inside the same scroller. The router
  /// passes the period section here, so this page stays testable alone.
  final Widget? footer;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => CumulativeDashboardCubit(context.read<CumulativeRepository>())..load(),
    child: _CumulativeDashboardView(footer: footer),
  );
}

class _CumulativeDashboardView extends StatelessWidget {
  const _CumulativeDashboardView({this.footer});

  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: EdgeInsets.all(spacing.lg),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: kAdminListMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.cumulativeTitle, style: theme.textTheme.titleLarge),
              SizedBox(height: spacing.md),
              Expanded(
                child: BlocBuilder<CumulativeDashboardCubit, CumulativeState>(
                  builder: (context, state) => switch (state) {
                    CumulativeInitial() || CumulativeLoading() => const LoadingView(),
                    CumulativeFailed(:final failure) => ErrorView(
                      message: failureMessage(failure, l10n),
                      onRetry: context.read<CumulativeDashboardCubit>().load,
                    ),
                    CumulativeLoaded(:final grandTotal, :final rows) =>
                      rows.isEmpty
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                GrandTotalHeader(total: grandTotal),
                                SizedBox(height: spacing.md),
                                Expanded(child: EmptyView(message: l10n.emptyDefault)),
                              ],
                            )
                          // One scroller for the whole screen: the figures, the
                          // two charts and the per-site list scroll together, so
                          // the page never nests a list inside a list.
                          : SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  GrandTotalHeader(total: grandTotal),
                                  SizedBox(height: spacing.md),
                                  CollectionRateRing(
                                    testsTotal: grandTotal.testsTotal,
                                    collectedTotal: grandTotal.collectedTotal,
                                    remaining: grandTotal.remaining,
                                  ),
                                  SizedBox(height: spacing.md),
                                  SiteComparisonChart(rows: rows),
                                  SizedBox(height: spacing.md),
                                  SiteTotalsTable(
                                    rows: rows,
                                    onSiteTap: (row) => context.go('/admin/finance/${row.siteId}'),
                                  ),
                                  ?footer,
                                ],
                              ),
                            ),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
