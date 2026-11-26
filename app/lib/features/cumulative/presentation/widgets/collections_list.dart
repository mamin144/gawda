import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../certificates/domain/certificate_files.dart' show formatDbDate;
import '../../domain/entities/collection_bucket.dart';
import '../../domain/entities/site_collection.dart';
import 'money_text.dart';

/// The receipts recorded for one site, newest first.
///
/// A column rather than a list view: the page scrolls as a whole, and a nested
/// scroller would trap the receipts in a box of their own.
class CollectionsList extends StatelessWidget {
  const CollectionsList({
    super.key,
    required this.collections,
    required this.buckets,
    required this.onDelete,
  });

  final List<SiteCollection> collections;
  final List<CollectionBucket> buckets;
  final void Function(String id, String? reason) onDelete;

  String _labelFor(String code) {
    for (final bucket in buckets) {
      if (bucket.code == code) return bucket.labelAr;
    }
    return code;
  }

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
            Text(l10n.collectionsTitle, style: theme.textTheme.titleMedium),
            SizedBox(height: spacing.md),
            if (collections.isEmpty)
              Text(l10n.collectionsEmpty, style: theme.textTheme.bodyMedium)
            else
              for (final row in collections)
                ListTile(
                  key: ValueKey('collection-${row.id}'),
                  contentPadding: EdgeInsets.zero,
                  title: MoneyText(row.amount, style: theme.textTheme.titleMedium),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_labelFor(row.bucket)),
                      Text(formatDbDate(row.collectedOn)),
                      if (row.reference != null) Text(row.reference!),
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: l10n.collectionDeleteReason,
                    onPressed: () => _confirmDelete(context, row),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  /// Asks for the reason before deleting: a receipt is removed from a figure
  /// the owner has already signed, so the audit trail records why.
  Future<void> _confirmDelete(BuildContext context, SiteCollection row) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.collectionDeleteReason),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(labelText: l10n.collectionDeleteReason),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text.trim()),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (reason == null) return;
    onDelete(row.id, reason.isEmpty ? null : reason);
  }
}
