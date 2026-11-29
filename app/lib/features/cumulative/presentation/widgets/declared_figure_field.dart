import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../certificates/domain/certificate_files.dart' show normalizeAmount;
import '../../domain/declared_variance.dart';
import 'money_text.dart';

/// What to store for a declared figure the site typed: the canonical decimal,
/// or null when the field is empty or cannot be read.
///
/// An unreadable figure is not a validation error: the variance never blocks
/// a save (spec, owner call 7). The field shows a warning saying it will not
/// be kept, and the paper is still recorded.
String? declaredFigureToSave(String raw) {
  if (raw.trim().isEmpty) return null;
  return normalizeAmount(raw);
}

/// The figure a site copies from its paper, with the system's own figure
/// beside it and, when they disagree, an inline warning naming the gap.
///
/// Information only: the field has no validator.
class DeclaredFigureField extends StatelessWidget {
  const DeclaredFigureField({
    super.key,
    required this.fieldKey,
    required this.controller,
    required this.label,
    required this.computed,
    this.readOnly = false,
    this.onChanged,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final String label;

  /// The database's figure, exact decimal text, or null when the site has
  /// no totals yet: then there is nothing to compare against.
  final String? computed;
  final bool readOnly;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          key: fieldKey,
          controller: controller,
          readOnly: readOnly,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(labelText: label),
          onChanged: onChanged,
        ),
        if (computed case final computed?) ...[
          SizedBox(height: spacing.xs),
          Row(
            children: [
              Text('${l10n.computedBySystemLabel}: ', style: theme.textTheme.bodySmall),
              MoneyText(computed, style: theme.textTheme.bodySmall),
            ],
          ),
          _VarianceWarning(controller: controller, computed: computed),
        ],
      ],
    );
  }
}

class _VarianceWarning extends StatelessWidget {
  const _VarianceWarning({required this.controller, required this.computed});

  final TextEditingController controller;
  final String computed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final l10n = AppLocalizations.of(context);
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final raw = value.text;
        final warning = switch (declaredVariance(
          declared: normalizeAmount(raw) ?? raw,
          computed: computed,
        )) {
          NoDeclaredFigure() || Matches() => null,
          Differs(:final signedMinorUnits) => l10n.declaredVarianceHint(
            groupMoneyDigits(_minorUnitsToAmount(signedMinorUnits)),
          ),
          Unreadable() => l10n.declaredVarianceUnreadable,
        };
        if (warning == null) return const SizedBox.shrink();
        return Padding(
          padding: EdgeInsets.only(top: spacing.xs),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, size: 18, color: theme.colorScheme.tertiary),
              SizedBox(width: spacing.xs),
              Expanded(
                child: Text(
                  warning,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.tertiary,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Signed piastres back to exact decimal text: 2500 is `25.00`, -5 is
/// `-0.05`. Integer arithmetic only.
String _minorUnitsToAmount(int minor) {
  final negative = minor < 0;
  final magnitude = negative ? -minor : minor;
  final whole = magnitude ~/ 100;
  final fraction = (magnitude % 100).toString().padLeft(2, '0');
  return '${negative ? '-' : ''}$whole.$fraction';
}
