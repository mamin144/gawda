import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../cumulative/domain/declared_variance.dart';
import '../../../cumulative/domain/money_minor_units.dart';
import '../../../cumulative/domain/repositories/cumulative_repository.dart';
import '../../../cumulative/presentation/widgets/money_text.dart';
import '../../../sites/domain/repositories/sites_repository.dart';
import '../../domain/entities/certificate.dart';
import '../../domain/entities/certificate_status.dart';
import '../../domain/repositories/certificates_repository.dart';
import '../bloc/admin_certificate_cubit.dart';
import '../certificate_labels.dart';
import '../widgets/attachment_preview.dart';
import '../widgets/certificate_status_chip.dart';
import 'review_queue_page.dart' show kAdminListMaxWidth;

/// Admin review of a single certificate: header, attachments and the
/// transitions allowed by its current status (Review Focus 1).
///
/// Rendered inside the admin shell, so it owns no Scaffold or AppBar.
class AdminCertificatePage extends StatelessWidget {
  const AdminCertificatePage({super.key, required this.certificateId, this.urlOpener});

  final String certificateId;

  /// Injected in tests; defaults to the system viewer.
  final UrlOpener? urlOpener;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AdminCertificateCubit(
        context.read<CertificatesRepository>(),
        context.read<SitesRepository>(),
        context.read<CumulativeRepository>(),
      )..open(certificateId),
      child: _AdminCertificateView(
        certificateId: certificateId,
        urlOpener: urlOpener ?? openInSystemViewer,
      ),
    );
  }
}

class _AdminCertificateView extends StatelessWidget {
  const _AdminCertificateView({required this.certificateId, required this.urlOpener});

  final String certificateId;
  final UrlOpener urlOpener;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<AdminCertificateCubit>();
    final spacing = Theme.of(context).extension<AppSpacing>()!;

    return BlocListener<AdminCertificateCubit, AdminCertificateState>(
      listenWhen: (previous, current) =>
          current is AdminCertificateLoaded &&
          current.actionError != null &&
          (previous is! AdminCertificateLoaded || previous.actionError != current.actionError),
      listener: (context, state) {
        final error = (state as AdminCertificateLoaded).actionError;
        if (error != null) {
          _showMessage(context, failureMessage(error, l10n));
        }
      },
      child: BlocBuilder<AdminCertificateCubit, AdminCertificateState>(
        builder: (context, state) => switch (state) {
          AdminCertificateLoading() => const LoadingView(),
          AdminCertificateError(:final failure) => Padding(
            padding: EdgeInsets.all(spacing.lg),
            child: ErrorView(
              message: failureMessage(failure, l10n),
              onRetry: () => cubit.open(certificateId),
            ),
          ),
          AdminCertificateLoaded(:final certificate) => _LoadedView(
            certificate: certificate,
            state: state,
            urlOpener: urlOpener,
          ),
        },
      ),
    );
  }
}

class _LoadedView extends StatelessWidget {
  const _LoadedView({
    required this.certificate,
    required this.state,
    required this.urlOpener,
  });

  final Certificate certificate;
  final AdminCertificateLoaded state;
  final UrlOpener urlOpener;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<AdminCertificateCubit>();
    final site = state.site;
    final busy = state.actionInFlight;

    return Padding(
      padding: EdgeInsets.all(spacing.lg),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: kAdminListMaxWidth),
          child: ListView(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          site == null
                              ? periodLabel(
                                  certificate.periodYear,
                                  certificate.periodMonth,
                                  certificate.periodHalf,
                                  l10n,
                                )
                              : '${site.code} — ${site.name}',
                          style: theme.textTheme.titleLarge,
                        ),
                        SizedBox(height: spacing.xs),
                        Wrap(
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
                      ],
                    ),
                  ),
                  SizedBox(width: spacing.md),
                  CertificateStatusChip(status: certificate.status),
                ],
              ),
              if (certificate.notes case final notes? when notes.isNotEmpty) ...[
                SizedBox(height: spacing.md),
                Text(notes, style: theme.textTheme.bodyMedium),
              ],
              if (certificate.returnNote case final note? when note.isNotEmpty) ...[
                SizedBox(height: spacing.sm),
                Text(
                  '${l10n.certificateReturnedNote}: $note',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              SizedBox(height: spacing.xl),
              Text(l10n.attachmentsTitle, style: theme.textTheme.titleMedium),
              SizedBox(height: spacing.sm),
              for (final attachment in state.attachments) ...[
                AttachmentPreview(
                  key: ValueKey(attachment.id),
                  attachment: attachment,
                  signedUrl: () => cubit.signedUrlFor(attachment),
                  urlOpener: urlOpener,
                ),
                SizedBox(height: spacing.sm),
              ],
              SizedBox(height: spacing.lg),
              if (state.siteTotals case final totals?) ...[
                _DeclaredVarianceRow(
                  declared: certificate.declaredTestsTotal,
                  computed: totals.testsTotalInclusive,
                ),
                SizedBox(height: spacing.lg),
              ],
              _actions(context, cubit, busy),
            ],
          ),
        ),
      ),
    );
  }

  /// Review Focus 1: approve/return only while in review, reopen only once
  /// approved; every other status has no transition for an admin.
  Widget _actions(BuildContext context, AdminCertificateCubit cubit, bool busy) {
    final l10n = AppLocalizations.of(context);
    switch (certificate.status) {
      case CertificateStatus.inReview:
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton.icon(
              onPressed: busy ? null : () => _approve(context, cubit),
              icon: const Icon(Icons.check_circle_outline),
              label: Text(l10n.actionApproveForSigning),
            ),
            OutlinedButton.icon(
              onPressed: busy ? null : () => _return(context, cubit),
              icon: const Icon(Icons.undo),
              label: Text(l10n.actionReturn),
            ),
          ],
        );
      case CertificateStatus.approved:
        return Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton.icon(
            onPressed: busy ? null : () => _reopen(context, cubit),
            icon: const Icon(Icons.lock_open),
            label: Text(l10n.actionReopen),
          ),
        );
      case CertificateStatus.draft:
      case CertificateStatus.returned:
      case CertificateStatus.awaitingSignature:
        return const SizedBox.shrink();
    }
  }

  Future<void> _approve(BuildContext context, AdminCertificateCubit cubit) async {
    final l10n = AppLocalizations.of(context);
    if (await cubit.approveForSigning() && context.mounted) {
      _showMessage(context, l10n.certificateApproved);
    }
  }

  Future<void> _return(BuildContext context, AdminCertificateCubit cubit) async {
    final l10n = AppLocalizations.of(context);
    final note = await _askForReason(
      context,
      title: l10n.returnDialogTitle,
      label: l10n.returnNoteLabel,
    );
    if (note == null || !context.mounted) {
      return;
    }
    if (await cubit.returnWithNote(note) && context.mounted) {
      _showMessage(context, l10n.certificateReturned);
    }
  }

  Future<void> _reopen(BuildContext context, AdminCertificateCubit cubit) async {
    final l10n = AppLocalizations.of(context);
    final reason = await _askForReason(
      context,
      title: l10n.reopenDialogTitle,
      label: l10n.reopenReasonLabel,
    );
    if (reason == null || !context.mounted) {
      return;
    }
    if (await cubit.reopen(reason) && context.mounted) {
      _showMessage(context, l10n.certificateReopened);
    }
  }
}

/// Modal text dialog with a required, trimmed value; null when cancelled.
Future<String?> _askForReason(
  BuildContext context, {
  required String title,
  required String label,
}) => showDialog<String>(
  context: context,
  builder: (context) => _ReasonDialog(title: title, label: label),
);

class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog({required this.title, required this.label});

  final String title;
  final String label;

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    Navigator.pop(context, _controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          maxLines: 3,
          decoration: InputDecoration(labelText: widget.label),
          validator: (value) => (value ?? '').trim().isEmpty ? l10n.fieldRequired : null,
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(onPressed: _submit, child: Text(l10n.save)),
      ],
    );
  }
}

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// The site's declared cumulative tests total against the system's inclusive
/// one (approved plus under review), shown above the sign action so the owner
/// sees the gap before signing. Information only: it never disables an action.
class _DeclaredVarianceRow extends StatelessWidget {
  const _DeclaredVarianceRow({required this.declared, required this.computed});

  final String? declared;
  final String computed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final l10n = AppLocalizations.of(context);
    final variance = declaredVariance(declared: declared, computed: computed);
    final (verdict, attention) = switch (variance) {
      Matches() => (l10n.declaredVarianceMatches, false),
      Differs(:final signedMinorUnits) => (
        l10n.declaredVarianceDiffers(
          '${signedMinorUnits > 0 ? '+' : ''}'
          '${groupMoneyDigits(minorUnitsToAmount(signedMinorUnits))}',
        ),
        true,
      ),
      NoDeclaredFigure() => (l10n.declaredVarianceMissing, false),
      Unreadable() => (l10n.declaredVarianceUnreadable, true),
    };
    final verdictColor = attention
        ? theme.colorScheme.tertiary
        : theme.colorScheme.onSurfaceVariant;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.declaredVarianceTitle, style: theme.textTheme.titleSmall),
            SizedBox(height: spacing.sm),
            if (declared case final declared?)
              _figure(l10n.declaredTestsTotalLabel, declared, theme),
            _figure(l10n.computedBySystemLabel, computed, theme),
            SizedBox(height: spacing.xs),
            Row(
              children: [
                if (attention) ...[
                  Icon(Icons.info_outline, size: 18, color: verdictColor),
                  SizedBox(width: spacing.xs),
                ],
                Expanded(
                  child: Text(
                    verdict,
                    style: theme.textTheme.bodyMedium?.copyWith(color: verdictColor),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _figure(String label, String amount, ThemeData theme) => Row(
    children: [
      Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
      MoneyText(amount, style: theme.textTheme.bodyMedium),
    ],
  );
}
