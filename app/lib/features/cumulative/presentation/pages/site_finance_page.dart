import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../certificates/presentation/pages/review_queue_page.dart' show kAdminListMaxWidth;
import '../../domain/entities/site_cumulative_total.dart';
import '../../domain/repositories/cumulative_repository.dart';
import '../bloc/site_finance_cubit.dart';
import '../widgets/collection_form.dart';
import '../widgets/collections_list.dart';
import '../widgets/money_text.dart';
import '../widgets/opening_balance_form.dart';

/// One site's financial history: the opening balance carried over from the
/// workbook, the receipts collected since, and the three figures the owner
/// signs.
///
/// Rendered inside the admin shell, so it owns no Scaffold or AppBar.
class SiteFinancePage extends StatelessWidget {
  const SiteFinancePage({super.key, required this.siteId});

  final String siteId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => SiteFinanceCubit(context.read<CumulativeRepository>())..load(siteId),
    child: const _SiteFinanceView(),
  );
}

class _SiteFinanceView extends StatelessWidget {
  const _SiteFinanceView();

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
          child: BlocBuilder<SiteFinanceCubit, SiteFinanceState>(
            builder: (context, state) => switch (state) {
              SiteFinanceInitial() || SiteFinanceLoading() => const LoadingView(),
              SiteFinanceFailed(:final failure) => ErrorView(
                message: failureMessage(failure, l10n),
                onRetry: context.read<SiteFinanceCubit>().retry,
              ),
              final SiteFinanceLoaded loaded => _LoadedView(state: loaded),
            },
          ),
        ),
      ),
    );
  }
}

class _LoadedView extends StatelessWidget {
  const _LoadedView({required this.state});

  final SiteFinanceLoaded state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<SiteFinanceCubit>();
    final failure = state.actionFailure;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            state.totals?.siteName ?? l10n.siteFinanceTitle,
            style: theme.textTheme.titleLarge,
          ),
          SizedBox(height: spacing.md),
          if (state.totals != null) ...[
            _TotalsHeader(totals: state.totals!),
            SizedBox(height: spacing.md),
          ],
          if (failure != null) ...[
            Card(
              color: theme.colorScheme.errorContainer,
              child: Padding(
                padding: EdgeInsets.all(spacing.md),
                child: Text(
                  failureMessage(failure, l10n),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onErrorContainer,
                  ),
                ),
              ),
            ),
            SizedBox(height: spacing.md),
          ],
          OpeningBalanceForm(
            siteId: state.siteId,
            initial: state.opening,
            onSave: cubit.saveOpening,
          ),
          SizedBox(height: spacing.md),
          CollectionForm(
            siteId: state.siteId,
            buckets: state.buckets,
            onAdd: cubit.addCollection,
          ),
          SizedBox(height: spacing.md),
          CollectionsList(
            collections: state.collections,
            buckets: state.buckets,
            onDelete: cubit.deleteCollection,
          ),
        ],
      ),
    );
  }
}

/// The site's three signed figures, read from the database.
class _TotalsHeader extends StatelessWidget {
  const _TotalsHeader({required this.totals});

  final SiteCumulativeTotal totals;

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
          runSpacing: spacing.md,
          children: [
            _Figure(label: l10n.totalTests, amount: totals.testsTotal),
            _Figure(label: l10n.totalCollected, amount: totals.collectedTotal),
            _Figure(
              label: totals.isOverpaid ? l10n.overpaidMarker : l10n.totalRemaining,
              amount: totals.remaining,
            ),
          ],
        ),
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
        Text(label, style: theme.textTheme.labelMedium),
        MoneyText(amount, style: theme.textTheme.titleLarge),
      ],
    );
  }
}
