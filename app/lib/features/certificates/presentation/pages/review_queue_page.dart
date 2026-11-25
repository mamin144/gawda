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
import '../../domain/entities/certificate_status.dart';
import '../../domain/repositories/certificates_repository.dart';
import '../bloc/admin_certificates_cubit.dart';
import '../widgets/certificate_tile.dart';

/// Widest the list grows to; wider screens centre it instead of stretching.
const double kAdminListMaxWidth = 900;

/// Admin review queue: every certificate awaiting review, across all sites the
/// caller may read, oldest submission first. Rendered inside the admin shell,
/// so it owns no Scaffold or AppBar.
class ReviewQueuePage extends StatelessWidget {
  const ReviewQueuePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AdminCertificatesCubit(
        context.read<CertificatesRepository>(),
        context.read<SitesRepository>(),
        sort: CertificateSort.oldestBySubmission,
        fixedStatus: CertificateStatus.inReview,
      )..load(),
      child: const _ReviewQueueView(),
    );
  }
}

class _ReviewQueueView extends StatelessWidget {
  const _ReviewQueueView();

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
              Text(l10n.reviewQueueTitle, style: theme.textTheme.titleLarge),
              SizedBox(height: spacing.md),
              Expanded(
                child: BlocBuilder<AdminCertificatesCubit, AdminCertificatesState>(
                  builder: (context, state) => switch (state) {
                    AdminCertificatesLoading() => const LoadingView(),
                    AdminCertificatesError(:final failure) => ErrorView(
                      message: failureMessage(failure, l10n),
                      onRetry: cubit.load,
                    ),
                    AdminCertificatesLoaded() => _QueueList(state: state),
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

class _QueueList extends StatelessWidget {
  const _QueueList({required this.state});

  final AdminCertificatesLoaded state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<AdminCertificatesCubit>();

    if (state.records.isEmpty) {
      return EmptyView(message: l10n.reviewQueueEmpty, icon: Icons.task_alt);
    }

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
