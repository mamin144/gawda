import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../certificates/presentation/pages/review_queue_page.dart' show kAdminListMaxWidth;
import '../../domain/audit_diff.dart';
import '../../domain/entities/audit_entry.dart';
import '../../domain/repositories/audit_repository.dart';
import '../audit_labels.dart';
import '../bloc/audit_cubit.dart';

/// Key of the "all entities" filter chip.
const Key kAuditAllChipKey = ValueKey('audit-chip-all');

/// Key of the filter chip for [entity].
Key auditEntityChipKey(String entity) => ValueKey('audit-chip-$entity');

/// Admin audit log: every recorded change, newest first, with an entity filter
/// and a paged list. Rendered inside the admin shell, so it owns no Scaffold or
/// AppBar.
class AuditLogPage extends StatelessWidget {
  const AuditLogPage({super.key, this.pageSize = 50});

  /// Page size handed to the cubit; injected by tests so a short list can still
  /// exercise the paging footer.
  final int pageSize;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          AuditCubit(context.read<AuditRepository>(), pageSize: pageSize)..load(),
      child: const _AuditLogView(),
    );
  }
}

class _AuditLogView extends StatelessWidget {
  const _AuditLogView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<AuditCubit>();

    return Padding(
      padding: EdgeInsets.all(spacing.lg),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: kAdminListMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.auditTitle, style: theme.textTheme.titleLarge),
              SizedBox(height: spacing.md),
              Expanded(
                child: BlocBuilder<AuditCubit, AuditState>(
                  builder: (context, state) => switch (state) {
                    AuditLoading() => const LoadingView(),
                    AuditError(:final failure) => ErrorView(
                      message: failureMessage(failure, l10n),
                      onRetry: cubit.load,
                    ),
                    AuditLoaded() => _AuditBody(state: state),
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

class _AuditBody extends StatelessWidget {
  const _AuditBody({required this.state});

  final AuditLoaded state;

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppSpacing>()!;
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<AuditCubit>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: spacing.sm,
          runSpacing: spacing.sm,
          children: [
            ChoiceChip(
              key: kAuditAllChipKey,
              label: Text(l10n.filterAll),
              selected: state.entity == null,
              onSelected: (_) => cubit.setEntity(null),
            ),
            for (final entity in kAuditEntities)
              ChoiceChip(
                key: auditEntityChipKey(entity),
                label: Text(auditEntityLabel(entity, l10n)),
                selected: state.entity == entity,
                onSelected: (_) => cubit.setEntity(entity),
              ),
          ],
        ),
        SizedBox(height: spacing.md),
        Expanded(
          child: state.entries.isEmpty
              ? EmptyView(message: l10n.auditEmpty, icon: Icons.history)
              : _AuditList(state: state),
        ),
      ],
    );
  }
}

class _AuditList extends StatelessWidget {
  const _AuditList({required this.state});

  final AuditLoaded state;

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppSpacing>()!;
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<AuditCubit>();
    final itemCount = state.entries.length + (state.hasMore ? 1 : 0);

    return RefreshIndicator(
      onRefresh: cubit.load,
      child: ListView.separated(
        padding: EdgeInsets.only(top: spacing.xs, bottom: spacing.xl),
        itemCount: itemCount,
        separatorBuilder: (context, index) => SizedBox(height: spacing.sm),
        itemBuilder: (context, index) {
          if (index == state.entries.length) {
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
          return _AuditRow(entry: state.entries[index]);
        },
      ),
    );
  }
}

class _AuditRow extends StatelessWidget {
  const _AuditRow({required this.entry});

  final AuditEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final l10n = AppLocalizations.of(context);
    final changes = changedFields(entry.before, entry.after);

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        key: ValueKey('audit-row-${entry.id}'),
        title: Text(
          auditActionLabel(entry.action, l10n),
          style: theme.textTheme.titleSmall,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: spacing.xs),
            Wrap(
              spacing: spacing.md,
              runSpacing: spacing.xs,
              children: [
                Text(auditEntityLabel(entry.entity, l10n)),
                Text(entry.actorName ?? l10n.auditActorUnknown),
                Text(_formatTimestamp(entry.createdAt)),
              ],
            ),
            if (entry.reason case final reason? when reason.isNotEmpty) ...[
              SizedBox(height: spacing.xs),
              Text('${l10n.auditReason}: $reason'),
            ],
          ],
        ),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        childrenPadding: EdgeInsets.fromLTRB(spacing.md, 0, spacing.md, spacing.md),
        children: [
          Text(l10n.auditChangedFields, style: theme.textTheme.labelLarge),
          SizedBox(height: spacing.sm),
          for (final change in changes)
            Padding(
              padding: EdgeInsets.only(bottom: spacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(change.field, style: theme.textTheme.bodyMedium),
                  Text(
                    '${l10n.auditBefore}: ${change.before ?? l10n.auditValueEmpty}',
                    style: theme.textTheme.bodySmall,
                  ),
                  Text(
                    '${l10n.auditAfter}: ${change.after ?? l10n.auditValueEmpty}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Timestamps are shown in the device's local time, minute precision.
String _formatTimestamp(DateTime createdAt) =>
    DateFormat('yyyy-MM-dd HH:mm').format(createdAt.toLocal());
