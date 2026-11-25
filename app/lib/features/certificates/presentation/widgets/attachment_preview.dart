import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/attachment.dart';
import '../certificate_labels.dart';

/// Opens [url]; injected so widget tests never reach the platform.
typedef UrlOpener = Future<bool> Function(Uri url);

/// Default opener: the system browser or document viewer.
Future<bool> openInSystemViewer(Uri url) => launchUrl(url, mode: LaunchMode.externalApplication);

/// One attachment: an inline preview for images and an action that opens the
/// stored file. The URL is signed on demand, never cached: signed URLs live
/// five minutes, so a cached one would hand the admin a dead link.
class AttachmentPreview extends StatefulWidget {
  const AttachmentPreview({
    super.key,
    required this.attachment,
    required this.signedUrl,
    required this.urlOpener,
  });

  final Attachment attachment;

  /// Returns a fresh signed URL, or null when signing failed (the cubit then
  /// surfaces the failure as the page's `actionError`).
  final Future<String?> Function() signedUrl;

  final UrlOpener urlOpener;

  @override
  State<AttachmentPreview> createState() => _AttachmentPreviewState();
}

class _AttachmentPreviewState extends State<AttachmentPreview> {
  Future<String?>? _preview;

  bool get _isImage => widget.attachment.mime.startsWith('image/');

  @override
  void initState() {
    super.initState();
    if (_isImage) {
      _preview = widget.signedUrl();
    }
  }

  Future<void> _open() async {
    final url = await widget.signedUrl();
    if (url == null || !mounted) {
      return;
    }
    // A device with no viewer for this type returns false, and a platform
    // channel can throw. Either way the admin must be told, or the button
    // looks broken.
    var opened = false;
    try {
      opened = await widget.urlOpener(Uri.parse(url));
    } on Object catch (_) {
      opened = false;
    }
    if (opened || !mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).attachmentOpenFailed)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final radii = theme.extension<AppRadii>()!;
    final l10n = AppLocalizations.of(context);
    final attachment = widget.attachment;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(_isImage ? Icons.image_outlined : Icons.picture_as_pdf_outlined),
                SizedBox(width: spacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(attachment.fileName),
                      Text(
                        attachmentKindLabel(attachment.kind, l10n),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (_isImage) ...[
              SizedBox(height: spacing.sm),
              FutureBuilder<String?>(
                future: _preview,
                builder: (context, snapshot) {
                  final url = snapshot.data;
                  if (url == null) {
                    return snapshot.connectionState == ConnectionState.done
                        ? Text(l10n.attachmentPreviewFailed)
                        : const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          );
                  }
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(radii.sm),
                    child: Image.network(
                      url,
                      fit: BoxFit.contain,
                      // A dead link must degrade to a message, not a red box.
                      errorBuilder: (context, error, stackTrace) =>
                          Text(l10n.attachmentPreviewFailed),
                    ),
                  );
                },
              ),
            ],
            SizedBox(height: spacing.sm),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: _open,
                icon: const Icon(Icons.open_in_new),
                label: Text(l10n.attachmentOpen),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
