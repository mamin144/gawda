import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../sites/domain/entities/site.dart';
import '../../domain/certificate_periods.dart';
import '../../domain/entities/certificate_status.dart';
import '../certificate_labels.dart';

/// Keys the widget tests use to open each dropdown.
const Key kSiteFilterKey = Key('records-filter-site');
const Key kPeriodFilterKey = Key('records-filter-period');
const Key kStatusFilterKey = Key('records-filter-status');

/// Width of one dropdown; wide enough for a period label and narrow enough
/// that three never overflow a small phone (they wrap instead).
const double _filterFieldWidth = 220;

/// Search, site, period and status filters for the admin records list.
///
/// The parent owns the values (they come from [AdminCertificatesCubit]); this
/// widget only renders them and reports changes. The dropdowns sit in a [Wrap]
/// so the bar reflows to one control per row on a narrow screen (DESIGN_SYSTEM
/// section 6).
class CertificateFilterBar extends StatefulWidget {
  const CertificateFilterBar({
    super.key,
    required this.sites,
    required this.periods,
    required this.siteId,
    required this.period,
    required this.status,
    required this.query,
    required this.onSiteChanged,
    required this.onPeriodChanged,
    required this.onStatusChanged,
    required this.onQueryChanged,
    required this.onClear,
  });

  final List<Site> sites;
  final List<PeriodRef> periods;
  final String? siteId;
  final PeriodRef? period;
  final CertificateStatus? status;

  /// The query as the cubit last recorded it; the field is reset when it
  /// changes from outside (clearing the filters).
  final String query;

  final ValueChanged<String?> onSiteChanged;
  final ValueChanged<PeriodRef?> onPeriodChanged;
  final ValueChanged<CertificateStatus?> onStatusChanged;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClear;

  @override
  State<CertificateFilterBar> createState() => _CertificateFilterBarState();
}

class _CertificateFilterBarState extends State<CertificateFilterBar> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.query,
  );

  @override
  void didUpdateWidget(CertificateFilterBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.query != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.query,
        selection: TextSelection.collapsed(offset: widget.query.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppSpacing>()!;
    final l10n = AppLocalizations.of(context);
    final hasFilters =
        widget.query.isNotEmpty ||
        widget.siteId != null ||
        widget.period != null ||
        widget.status != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: l10n.recordsSearchHint,
            prefixIcon: const Icon(Icons.search),
            isDense: true,
          ),
          onChanged: widget.onQueryChanged,
        ),
        SizedBox(height: spacing.sm),
        Wrap(
          spacing: spacing.sm,
          runSpacing: spacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: _filterFieldWidth,
              child: DropdownButtonFormField<String?>(
                key: kSiteFilterKey,
                initialValue: widget.siteId,
                isExpanded: true,
                isDense: true,
                decoration: InputDecoration(
                  labelText: l10n.filterSite,
                  isDense: true,
                ),
                items: [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(l10n.filterAll),
                  ),
                  for (final site in widget.sites)
                    DropdownMenuItem<String?>(
                      value: site.id,
                      child: Text('${site.code} — ${site.name}'),
                    ),
                ],
                onChanged: widget.onSiteChanged,
              ),
            ),
            SizedBox(
              width: _filterFieldWidth,
              child: DropdownButtonFormField<PeriodRef?>(
                key: kPeriodFilterKey,
                initialValue: widget.period,
                isExpanded: true,
                isDense: true,
                decoration: InputDecoration(
                  labelText: l10n.filterPeriod,
                  isDense: true,
                ),
                items: [
                  DropdownMenuItem<PeriodRef?>(
                    value: null,
                    child: Text(l10n.filterAll),
                  ),
                  for (final period in widget.periods)
                    DropdownMenuItem<PeriodRef?>(
                      value: period,
                      child: Text(
                        periodLabel(
                          period.year,
                          period.month,
                          period.half,
                          l10n,
                        ),
                      ),
                    ),
                ],
                onChanged: widget.onPeriodChanged,
              ),
            ),
            SizedBox(
              width: _filterFieldWidth,
              child: DropdownButtonFormField<CertificateStatus?>(
                key: kStatusFilterKey,
                initialValue: widget.status,
                isExpanded: true,
                isDense: true,
                decoration: InputDecoration(
                  labelText: l10n.filterStatus,
                  isDense: true,
                ),
                items: [
                  DropdownMenuItem<CertificateStatus?>(
                    value: null,
                    child: Text(l10n.filterAll),
                  ),
                  for (final status in CertificateStatus.values)
                    DropdownMenuItem<CertificateStatus?>(
                      value: status,
                      child: Text(certificateStatusLabel(status, l10n)),
                    ),
                ],
                onChanged: widget.onStatusChanged,
              ),
            ),
            if (hasFilters)
              TextButton.icon(
                onPressed: widget.onClear,
                icon: const Icon(Icons.filter_alt_off_outlined),
                label: Text(l10n.filtersClear),
              ),
          ],
        ),
      ],
    );
  }
}
