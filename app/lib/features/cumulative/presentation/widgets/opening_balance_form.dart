import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../certificates/domain/certificate_files.dart' show formatDbDate, normalizeAmount;
import '../../domain/entities/site_opening_balance.dart';
import '../../domain/money_minor_units.dart';

/// The site's pre-app history: the workbook's `C`, `D` and `E` and the date
/// they stop at.
///
/// `F` is not a field here. The database derives it, and a form that let it be
/// typed would invite a row whose parts do not add up to the figure the owner
/// signs.
class OpeningBalanceForm extends StatefulWidget {
  const OpeningBalanceForm({
    super.key,
    required this.siteId,
    required this.initial,
    required this.onSave,
  });

  final String siteId;
  final SiteOpeningBalance? initial;
  final void Function(SiteOpeningBalance balance) onSave;

  @override
  State<OpeningBalanceForm> createState() => _OpeningBalanceFormState();
}

class _OpeningBalanceFormState extends State<OpeningBalanceForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _works;
  late final TextEditingController _settledFirst;
  late final TextEditingController _settledSecond;
  late final TextEditingController _sourceNote;
  late DateTime _cutoff;
  bool _settledExceedsWorks = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _works = TextEditingController(text: initial?.worksToCutoff ?? '');
    _settledFirst = TextEditingController(text: initial?.settledFirst ?? '');
    _settledSecond = TextEditingController(text: initial?.settledSecond ?? '');
    _sourceNote = TextEditingController(text: initial?.sourceNote ?? '');
    _cutoff = initial?.cutoffDate ?? DateTime.now();
  }

  @override
  void didUpdateWidget(OpeningBalanceForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    final initial = widget.initial;
    if (initial == null || initial == oldWidget.initial) return;
    _works.text = initial.worksToCutoff;
    _settledFirst.text = initial.settledFirst;
    _settledSecond.text = initial.settledSecond;
    _sourceNote.text = initial.sourceNote ?? '';
    _cutoff = initial.cutoffDate;
  }

  @override
  void dispose() {
    _works.dispose();
    _settledFirst.dispose();
    _settledSecond.dispose();
    _sourceNote.dispose();
    super.dispose();
  }

  Future<void> _pickCutoff() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _cutoff,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) setState(() => _cutoff = picked);
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final works = normalizeAmount(_works.text)!;
    final settledFirst = normalizeAmount(_settledFirst.text)!;
    final settledSecond = normalizeAmount(_settledSecond.text)!;
    // The same rule as the database's `settled_within_works` check, applied
    // here so the owner sees a sentence about the figures instead of a
    // constraint violation from the server.
    final exceeds =
        amountToMinorUnits(settledFirst) + amountToMinorUnits(settledSecond) >
        amountToMinorUnits(works);
    if (_settledExceedsWorks != exceeds) setState(() => _settledExceedsWorks = exceeds);
    if (exceeds) return;
    final note = _sourceNote.text.trim();
    widget.onSave(
      SiteOpeningBalance(
        siteId: widget.siteId,
        cutoffDate: _cutoff,
        worksToCutoff: works,
        settledFirst: settledFirst,
        settledSecond: settledSecond,
        sourceNote: note.isEmpty ? null : note,
      ),
    );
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
              Text(l10n.openingBalanceTitle, style: theme.textTheme.titleMedium),
              SizedBox(height: spacing.md),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.cutoffDateLabel),
                subtitle: Text(formatDbDate(_cutoff)),
                trailing: const Icon(Icons.calendar_today),
                onTap: _pickCutoff,
              ),
              SizedBox(height: spacing.md),
              _MoneyField(controller: _works, label: l10n.worksToCutoffLabel),
              SizedBox(height: spacing.md),
              _MoneyField(controller: _settledFirst, label: l10n.settledFirstLabel),
              SizedBox(height: spacing.md),
              _MoneyField(controller: _settledSecond, label: l10n.settledSecondLabel),
              SizedBox(height: spacing.md),
              TextFormField(
                controller: _sourceNote,
                decoration: InputDecoration(labelText: l10n.sourceNoteLabel),
              ),
              if (_settledExceedsWorks) ...[
                SizedBox(height: spacing.md),
                Text(
                  l10n.errorSettledExceedsWorks,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              SizedBox(height: spacing.lg),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: FilledButton(onPressed: _submit, child: Text(l10n.save)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A non-negative money field: the workbook's own columns never go below zero.
class _MoneyField extends StatelessWidget {
  const _MoneyField({required this.controller, required this.label});

  final TextEditingController controller;
  final String label;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textDirection: TextDirection.ltr,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(labelText: label),
      validator: (value) =>
          normalizeAmount(value ?? '') == null ? l10n.certificateAmountInvalid : null,
    );
  }
}
