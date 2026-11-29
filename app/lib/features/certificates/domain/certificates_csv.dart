import '../../../l10n/gen/app_localizations.dart';
import '../../sites/domain/entities/site.dart';
import '../presentation/certificate_labels.dart';
import 'certificate_files.dart';
import 'entities/certificate.dart';

/// The admin records list as CSV rows: site, period, date, amount (verbatim),
/// Arabic status and notes. A site the caller cannot see keeps its row with
/// the id in place of a name, rather than silently dropping a certificate.
({List<String> header, List<List<String>> rows}) certificatesCsv(
  List<Certificate> records,
  List<Site> sites,
  AppLocalizations l10n,
) {
  final byId = {for (final site in sites) site.id: site};
  return (
    header: [
      l10n.siteNameLabel,
      l10n.siteCodeLabel,
      l10n.filterPeriod,
      l10n.certificateDate,
      l10n.certificateAmount,
      l10n.certificateStatus,
      l10n.certificateNotes,
    ],
    rows: [
      for (final c in records)
        [
          byId[c.siteId]?.name ?? c.siteId,
          byId[c.siteId]?.code ?? '',
          periodLabel(c.periodYear, c.periodMonth, c.periodHalf, l10n),
          formatDbDate(c.certificateDate),
          c.amount,
          certificateStatusLabel(c.status, l10n),
          c.notes ?? '',
        ],
    ],
  );
}
