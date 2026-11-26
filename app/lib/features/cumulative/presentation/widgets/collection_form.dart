import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../certificates/domain/certificate_files.dart' show formatDbDate;
import '../../domain/collection_amount.dart';
import '../../domain/entities/collection_bucket.dart';
import '../../domain/entities/site_collection.dart';

/// One collection receipt: which bucket it was paid into, how much, when.
///
/// The buckets come from the database, never from a list in this file: which
/// bucket counts toward the collected total is data the owner can change
/// without a new build.
class CollectionForm extends StatefulWidget {
  const CollectionForm({
    super.key,
    required this.siteId,
    required this.buckets,
    required this.onAdd,
  });

  final String siteId;
  final List<CollectionBucket> buckets;
  final void Function(SiteCollection collection) onAdd;

  @override
  State<CollectionForm> createState() => _CollectionFormState();
}

class _CollectionFormState extends State<CollectionForm> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _reference = TextEditingController();
  late DateTime _collectedOn;
  String? _bucket;

  @override
  void initState() {
    super.initState();
    _collectedOn = DateTime.now();
    _bucket = widget.buckets.isEmpty ? null : widget.buckets.first.code;
  }

  @override
  void didUpdateWidget(CollectionForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    final codes = widget.buckets.map((b) => b.code);
    if (_bucket != null && codes.contains(_bucket)) return;
    _bucket = codes.isEmpty ? null : codes.first;
  }

  @override
  void dispose() {
    _amount.dispose();
    _reference.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _collectedOn,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) setState(() => _collectedOn = picked);
  }

  void _submit() {
    final bucket = _bucket;
    if (bucket == null) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final reference = _reference.text.trim();
    widget.onAdd(
      SiteCollection(
        id: '',
        siteId: widget.siteId,
        bucket: bucket,
        amount: normalizeSignedAmount(_amount.text)!,
        collectedOn: _collectedOn,
        reference: reference.isEmpty ? null : reference,
      ),
    );
    _amount.clear();
    _reference.clear();
    _formKey.currentState?.reset();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final l10n = AppLocalizations.of(context);

    return Card(
      child: Padding(
        padding: EdgeInsets.all(spacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // No heading: the add button names this form, and a heading
              // carrying the same words would make `إضافة تحصيل` ambiguous.
              DropdownButtonFormField<String>(
                initialValue: _bucket,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.collectionBucketLabel),
                items: [
                  for (final bucket in widget.buckets)
                    DropdownMenuItem(value: bucket.code, child: Text(bucket.labelAr)),
                ],
                onChanged: (code) => setState(() => _bucket = code),
              ),
              SizedBox(height: spacing.md),
              TextFormField(
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(labelText: l10n.collectionAmountLabel),
                validator: (value) => normalizeSignedAmount(value ?? '') == null
                    ? l10n.collectionAmountInvalid
                    : null,
              ),
              SizedBox(height: spacing.md),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.collectionDateLabel),
                subtitle: Text(formatDbDate(_collectedOn)),
                trailing: const Icon(Icons.calendar_today),
                onTap: _pickDate,
              ),
              SizedBox(height: spacing.md),
              TextFormField(
                controller: _reference,
                decoration: InputDecoration(labelText: l10n.collectionReferenceLabel),
              ),
              SizedBox(height: spacing.lg),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: FilledButton(
                  onPressed: _submit,
                  child: Text(l10n.collectionAddButton),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
