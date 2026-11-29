import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../certificates/domain/entities/certificate.dart';
import '../../../certificates/domain/entities/certificate_status.dart';
import '../../../certificates/domain/repositories/certificates_repository.dart';
import '../../../certificates/presentation/certificate_labels.dart';
import '../../../certificates/presentation/widgets/certificate_status_chip.dart';
import '../../../certificates/presentation/widgets/period_picker.dart';
import '../../../cumulative/presentation/widgets/money_text.dart';
import '../../../sites/domain/entities/site.dart';
import '../../../sites/domain/repositories/sites_repository.dart';
import '../../domain/entities/dashboard_totals.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../bloc/dashboard_cubit.dart';

/// The foot of the admin dashboard: one half-month period at a time. How
/// many certificates sit in each status, what each site entered, and what
/// needs the owner's attention - sites late by their due day (Q26),
/// certificates in review, certificates returned.
///
/// Sits inside the dashboard's own scroller, so it never scrolls itself.
class PeriodSection extends StatelessWidget {
  const PeriodSection({super.key, this.now = DateTime.now});

  /// The clock, injected so the default period is deterministic in tests.
  final DateTime Function() now;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => DashboardCubit(
      context.read<DashboardRepository>(),
      context.read<SitesRepository>(),
      context.read<CertificatesRepository>(),
      now: now,
    )..load(),
    child: _PeriodSectionView(now: now),
  );
}

class _PeriodSectionView extends StatelessWidget {
  const _PeriodSectionView({required this.now});

  final DateTime Function() now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: spacing.xl),
        Text(l10n.dashboardPeriodSectionTitle, style: theme.textTheme.titleLarge),
        SizedBox(height: spacing.md),
        BlocBuilder<DashboardCubit, DashboardState>(
          builder: (context, state) => switch (state) {
            DashboardLoading() => Padding(
              padding: EdgeInsets.all(spacing.lg),
              child: const Center(child: CircularProgressIndicator()),
            ),
            DashboardError(:final failure) => SizedBox(
              height: 200,
              child: ErrorView(
                message: failureMessage(failure, l10n),
                onRetry: context.read<DashboardCubit>().load,
              ),
            ),
            final DashboardLoaded loaded => _Loaded(state: loaded, now: now),
          },
        ),
      ],
    );
  }
}

class _Loaded extends StatelessWidget {
  const _Loaded({required this.state, required this.now});

  final DashboardLoaded state;
  final DateTime Function() now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<DashboardCubit>();
    final sitesByName = [...state.sites]..sort((a, b) => a.name.compareTo(b.name));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: spacing.md,
          runSpacing: spacing.sm,
          children: [
            SizedBox(
              width: 260,
              child: PeriodPicker(
                key: ValueKey(state.period),
                value: state.period,
                now: now(),
                onChanged: cubit.setPeriod,
              ),
            ),
            SizedBox(
              width: 260,
              child: DropdownButtonFormField<String?>(
                key: ValueKey('period-site-${state.siteId}'),
                initialValue: state.siteId,
                isExpanded: true,
                isDense: true,
                decoration: InputDecoration(labelText: l10n.filterSite, isDense: true),
                items: [
                  DropdownMenuItem<String?>(value: null, child: Text(l10n.filterAll)),
                  for (final site in sitesByName)
                    DropdownMenuItem<String?>(value: site.id, child: Text(site.name)),
                ],
                onChanged: cubit.setSite,
              ),
            ),
          ],
        ),
        SizedBox(height: spacing.lg),
        Text(l10n.dashboardStatusPanelTitle, style: theme.textTheme.titleMedium),
        SizedBox(height: spacing.sm),
        _StatusPanel(counts: state.statusCounts),
        SizedBox(height: spacing.lg),
        Text(l10n.dashboardPeriodTotalsTitle, style: theme.textTheme.titleMedium),
        SizedBox(height: spacing.sm),
        _PeriodTotals(totals: state.totals),
        SizedBox(height: spacing.lg),
        Text(l10n.dashboardNeedsAttentionTitle, style: theme.textTheme.titleMedium),
        SizedBox(height: spacing.sm),
        _NeedsAttention(state: state),
      ],
    );
  }
}

class _StatusPanel extends StatelessWidget {
  const _StatusPanel({required this.counts});

  final List<StatusCount> counts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final l10n = AppLocalizations.of(context);
    final byStatus = {for (final c in counts) c.status: c.count};

    return Wrap(
      spacing: spacing.sm,
      runSpacing: spacing.sm,
      children: [
        for (final status in CertificateStatus.values)
          Builder(
            builder: (context) {
              final colors = certificateStatusColors(theme, status);
              // The label is always beside the colour: status is never carried
              // by colour alone.
              return Container(
                key: ValueKey('status-tile-${status.toDb()}'),
                constraints: const BoxConstraints(minWidth: 120, minHeight: 48),
                padding: EdgeInsets.all(spacing.md),
                decoration: BoxDecoration(
                  color: colors.container,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      certificateStatusLabel(status, l10n),
                      style: theme.textTheme.bodyMedium?.copyWith(color: colors.on),
                    ),
                    Text(
                      '${byStatus[status] ?? 0}',
                      style: theme.textTheme.headlineSmall?.copyWith(color: colors.on),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}

class _PeriodTotals extends StatelessWidget {
  const _PeriodTotals({required this.totals});

  final List<SitePeriodTotal> totals;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Card(
      child: Column(
        children: [
          ListTile(
            dense: true,
            title: Text(l10n.siteNameLabel, style: theme.textTheme.labelLarge),
            trailing: Text(l10n.dashboardTotalAmount, style: theme.textTheme.labelLarge),
          ),
          const Divider(height: 1),
          for (final row in totals)
            ListTile(
              title: Text(row.siteName, maxLines: 2, overflow: TextOverflow.ellipsis),
              subtitle: Text('${l10n.dashboardCertificateCount}: ${row.certificateCount}'),
              trailing: MoneyText(row.totalAmount, style: theme.textTheme.titleSmall),
            ),
        ],
      ),
    );
  }
}

class _NeedsAttention extends StatelessWidget {
  const _NeedsAttention({required this.state});

  final DashboardLoaded state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final l10n = AppLocalizations.of(context);
    final empty = state.late.isEmpty && state.inReview.isEmpty && state.returned.isEmpty;
    if (empty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: spacing.md),
        child: Text(l10n.dashboardNeedsAttentionEmpty, style: theme.textTheme.bodyMedium),
      );
    }

    final siteNames = {for (final Site site in state.sites) site.id: site.name};
    String siteName(Certificate c) => siteNames[c.siteId] ?? c.siteId;

    return Card(
      child: Column(
        children: [
          for (final late in state.late)
            ListTile(
              key: ValueKey('late-${late.siteId}'),
              leading: Icon(Icons.schedule, color: theme.colorScheme.error),
              title: Text(late.siteName),
              subtitle: Text(switch (late.lateness) {
                Lateness.notSubmitted => l10n.dashboardLateNotSubmitted(
                  arabicDayLabel(late.dueOn, l10n),
                ),
                Lateness.submittedLate => l10n.dashboardLateSubmitted(
                  arabicDayLabel((late.submittedAt ?? late.dueOn).toLocal(), l10n),
                ),
              }),
            ),
          for (final certificate in [...state.inReview, ...state.returned])
            ListTile(
              key: ValueKey('attention-${certificate.id}'),
              title: Text(siteName(certificate)),
              subtitle: Text(
                periodLabel(
                  certificate.periodYear,
                  certificate.periodMonth,
                  certificate.periodHalf,
                  l10n,
                ),
              ),
              trailing: CertificateStatusChip(status: certificate.status),
              onTap: () => context.go('/admin/review/${certificate.id}'),
            ),
        ],
      ),
    );
  }
}
