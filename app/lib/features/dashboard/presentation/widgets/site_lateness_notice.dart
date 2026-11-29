import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../certificates/domain/certificate_periods.dart';
import '../../../certificates/presentation/certificate_labels.dart';
import '../../domain/entities/dashboard_totals.dart';
import '../../domain/period_due.dart';
import '../../domain/repositories/dashboard_repository.dart';

/// Tells a site user when their certificate for the period that most recently
/// fell due is late (owner, Q26): never submitted, or submitted after the due
/// day. RLS returns only the user's own sites.
///
/// Information only: it never blocks anything, and a failed read shows
/// nothing rather than putting an error on the site's dashboard.
class SiteLatenessNotice extends StatefulWidget {
  const SiteLatenessNotice({super.key, this.now = DateTime.now});

  final DateTime Function() now;

  @override
  State<SiteLatenessNotice> createState() => _SiteLatenessNoticeState();
}

class _SiteLatenessNoticeState extends State<SiteLatenessNotice> {
  late final PeriodRef _period = latestDuePeriod(widget.now());
  late final Future<List<PeriodLateness>> _late = context
      .read<DashboardRepository>()
      .periodLateness(_period)
      .then((result) => result.getOrElse((_) => const []));

  @override
  Widget build(BuildContext context) => FutureBuilder<List<PeriodLateness>>(
    future: _late,
    builder: (context, snapshot) {
      final rows = snapshot.data ?? const [];
      if (rows.isEmpty) return const SizedBox.shrink();
      final theme = Theme.of(context);
      final spacing = theme.extension<AppSpacing>()!;
      final l10n = AppLocalizations.of(context);
      final period = periodPickerLabel(_period, l10n);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final row in rows)
            Card(
              color: theme.colorScheme.tertiaryContainer,
              child: ListTile(
                leading: Icon(Icons.schedule, color: theme.colorScheme.onTertiaryContainer),
                title: rows.length > 1 ? Text(row.siteName) : null,
                subtitle: Text(
                  switch (row.lateness) {
                    Lateness.notSubmitted => l10n.siteLateNotSubmitted(
                      period,
                      arabicDayLabel(row.dueOn, l10n),
                    ),
                    Lateness.submittedLate => l10n.siteLateSubmitted(
                      period,
                      arabicDayLabel(row.dueOn, l10n),
                    ),
                  },
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onTertiaryContainer,
                  ),
                ),
              ),
            ),
          SizedBox(height: spacing.sm),
        ],
      );
    },
  );
}
