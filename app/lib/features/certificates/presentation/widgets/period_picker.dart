import 'package:flutter/material.dart';

import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/certificate_periods.dart';
import '../certificate_labels.dart';

const kPeriodPickerKey = Key('period-picker');

/// Picks the half-month a certificate belongs to, instead of a calendar date.
///
/// Offers the 24 most recent periods, newest first. A stored [value] older
/// than that window (an editable draft or a returned certificate from long
/// ago) is put at the top of the list, because the dropdown asserts when its
/// value matches no item.
class PeriodPicker extends StatelessWidget {
  const PeriodPicker({super.key, required this.value, required this.onChanged, required this.now});

  final PeriodRef value;
  final ValueChanged<PeriodRef> onChanged;

  /// The clock, supplied by the caller so the list is deterministic in tests.
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final recent = recentPeriods(now);
    final periods = recent.contains(value) ? recent : [value, ...recent];

    return DropdownButtonFormField<PeriodRef>(
      key: kPeriodPickerKey,
      initialValue: value,
      isExpanded: true,
      isDense: true,
      decoration: InputDecoration(labelText: l10n.certificatePeriodPicker, isDense: true),
      items: [
        for (final period in periods)
          DropdownMenuItem<PeriodRef>(value: period, child: Text(periodPickerLabel(period, l10n))),
      ],
      onChanged: (period) {
        if (period != null) onChanged(period);
      },
    );
  }
}
