import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/certificate.dart';
import '../certificate_labels.dart';
import 'certificate_status_chip.dart';

/// One certificate in an admin list: site code, period, amount and status.
///
/// The amount is rendered as the string the database returned; it is never
/// parsed into a `double` (AGENTS.md).
class CertificateTile extends StatelessWidget {
  const CertificateTile({
    super.key,
    required this.certificate,
    required this.siteCode,
    this.onTap,
  });

  final Certificate certificate;

  /// Code of the certificate's site, resolved by the caller from the site list.
  final String siteCode;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final l10n = AppLocalizations.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        onTap: onTap,
        title: Text(siteCode),
        subtitle: Padding(
          padding: EdgeInsets.only(top: spacing.xs),
          child: Wrap(
            spacing: spacing.md,
            runSpacing: spacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                periodLabel(
                  certificate.periodYear,
                  certificate.periodMonth,
                  certificate.periodHalf,
                  l10n,
                ),
              ),
              Text(certificate.amount, style: theme.textTheme.titleSmall),
            ],
          ),
        ),
        trailing: CertificateStatusChip(status: certificate.status),
      ),
    );
  }
}
