import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../sites/domain/repositories/sites_repository.dart';
import '../../domain/certificate_periods.dart';
import '../../domain/repositories/certificates_repository.dart';
import '../bloc/admin_certificates_cubit.dart';
import '../widgets/certificate_filter_bar.dart';
import '../widgets/certificate_tile.dart';
import 'review_queue_page.dart' show kAdminListMaxWidth;

/// Admin records: every certificate of every site the caller may read, newest
/// first, with free-text search (site code or name) and site, period and status
/// filters. Rendered inside the admin shell, so it owns no Scaffold or AppBar.
class AdminRecordsPage extends StatelessWidget {
  const AdminRecordsPage({super.key, this.now});

  /// Clock used to build the period filter options; injected by tests so the
  /// list of periods is stable.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AdminCertificatesCubit(
        context.read<CertificatesRepository>(),
        context.read<SitesRepository>(),
      )..load(),
      child: _AdminRecordsView(now: now ?? DateTime.now()),
    );
  }
}

class _AdminRecordsView extends StatelessWidget {
  const _AdminRecordsView({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<AdminCertificatesCubit>();

    return Padding(
      padding: EdgeInsets.all(spacing.lg),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: kAdminListMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.adminRecordsTitle, style: theme.textTheme.titleLarge),
              SizedBox(height: spacing.md),
              Expanded(
                child: BlocBuilder<AdminCertificatesCubit, AdminCertificatesState>(
                  builder: (context, state) => switch (state) {
                    AdminCertificatesLoading() => const LoadingView(),
                    AdminCertificatesError(:final failure) => ErrorView(
                      message: failureMessage(failure, l10n),
                      onRetry: cubit.load,
                    ),
                    AdminCertificatesLoaded() => _RecordsBody(state: state, now: now),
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

class _RecordsBody extends StatelessWidget {
  const _RecordsBody({required this.state, required this.now});

  final AdminCertificatesLoaded state;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppSpacing>()!;
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<AdminCertificatesCubit>();
    final filtered =
        state.query.isNotEmpty ||
        state.siteId != null ||
        state.period != null ||
        state.status != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CertificateFilterBar(
          sites: state.sites,
          periods: recentPeriods(now),
          siteId: state.siteId,
          period: state.period,
          status: state.status,
          query: state.query,
          onSiteChanged: cubit.setSite,
          onPeriodChanged: cubit.setPeriod,
          onStatusChanged: cubit.setStatus,
          onQueryChanged: cubit.setQuery,
          onClear: cubit.clearFilters,
        ),
        SizedBox(height: spacing.md),
        Expanded(
          child: state.records.isEmpty
              ? EmptyView(
                  message: filtered ? l10n.recordsEmptySearch : l10n.recordsEmpty,
                  icon: filtered ? Icons.search_off : Icons.folder_open_outlined,
                )
              : _RecordsList(state: state),
        ),
      ],
    );
  }
}

class _RecordsList extends StatelessWidget {
  const _RecordsList({required this.state});

  final AdminCertificatesLoaded state;

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppSpacing>()!;
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<AdminCertificatesCubit>();

    final codes = {for (final site in state.sites) site.id: site.code};
    final itemCount = state.records.length + (state.hasMore ? 1 : 0);

    return RefreshIndicator(
      onRefresh: cubit.load,
      child: ListView.separated(
        padding: EdgeInsets.only(top: spacing.xs, bottom: spacing.xl),
        itemCount: itemCount,
        separatorBuilder: (context, index) => SizedBox(height: spacing.sm),
        itemBuilder: (context, index) {
          if (index == state.records.length) {
            return Center(
              child: state.loadingMore
                  ? const Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator(),
                    )
                  : TextButton(
                      onPressed: cubit.loadMore,
                      child: Text(l10n.loadMore),
                    ),
            );
          }
          final record = state.records[index];
          return CertificateTile(
            certificate: record,
            siteCode: codes[record.siteId] ?? '',
            onTap: () => context.go('/admin/review/${record.id}'),
          );
        },
      ),
    );
  }
}
