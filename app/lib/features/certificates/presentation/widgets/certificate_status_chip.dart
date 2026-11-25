import 'package:flutter/material.dart';

import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/certificate_status.dart';
import '../certificate_labels.dart';

/// Status pill for a certificate, coloured by [certificateStatusColors]
/// (PROJECT_PLAN section 11).
class CertificateStatusChip extends StatelessWidget {
  const CertificateStatusChip({super.key, required this.status});

  final CertificateStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final radii = theme.extension<AppRadii>()!;
    final colors = certificateStatusColors(theme, status);
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: spacing.sm, vertical: spacing.xs),
      decoration: BoxDecoration(
        color: colors.container,
        borderRadius: BorderRadius.circular(radii.sm),
      ),
      child: Text(
        certificateStatusLabel(status, l10n),
        style: theme.textTheme.labelSmall?.copyWith(color: colors.on),
      ),
    );
  }
}
