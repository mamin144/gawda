import 'package:crypto/crypto.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/error/entry_failure_message.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../certificates/domain/certificate_files.dart';
import '../../domain/collection_amount.dart';
import '../bloc/site_collection_cubit.dart';
import '../widgets/declared_figure_field.dart';
import '../widgets/money_text.dart';

const kLetterAmountKey = Key('letter-amount');
const kLetterDeclaredKey = Key('letter-declared-total');
const kLetterPickFileKey = Key('letter-pick-file');
const kLetterSubmitKey = Key('letter-submit');

/// A file the user picked, before validation.
typedef PickedLetter = ({String name, List<int> bytes});

enum LetterSource { camera, gallery, file }

/// Opens a picker. Injected in tests so no platform channel is touched.
typedef LetterPicker = Future<PickedLetter?> Function(LetterSource source);

/// The site user's collections form: one letter from the finance authority,
/// with its mandatory scan.
///
/// The bucket is never shown: the database records a site's letter as
/// finance_authority. The site sees its own collected total, never a list of
/// receipts (owner, Q6). Host-agnostic: no Scaffold of its own.
class SiteCollectionEntryBody extends StatefulWidget {
  const SiteCollectionEntryBody({super.key, this.pickLetter});

  final LetterPicker? pickLetter;

  @override
  State<SiteCollectionEntryBody> createState() => _SiteCollectionEntryBodyState();
}

class _SiteCollectionEntryBodyState extends State<SiteCollectionEntryBody> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _reference = TextEditingController();
  final _declared = TextEditingController();
  DateTime _letterDate = _today();
  ({String name, List<int> bytes, String mime, String sha256Hex})? _letter;
  bool _letterMissing = false;

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void dispose() {
    _amount.dispose();
    _reference.dispose();
    _declared.dispose();
    super.dispose();
  }

  SiteCollectionCubit get _cubit => context.read<SiteCollectionCubit>();

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<PickedLetter?> _defaultPick(LetterSource source) async {
    if (source == LetterSource.file) {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
        withData: true,
      );
      final file = result?.files.firstOrNull;
      final bytes = file?.bytes;
      if (file == null || bytes == null) return null;
      return (name: file.name, bytes: bytes);
    }
    final picked = await ImagePicker().pickImage(
      source: source == LetterSource.camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 80,
    );
    if (picked == null) return null;
    return (name: picked.name, bytes: await picked.readAsBytes());
  }

  /// The same checks the certificate upload makes, before anything is sent.
  Future<void> _pick(LetterSource source) async {
    final l10n = AppLocalizations.of(context);
    final picked = await (widget.pickLetter ?? _defaultPick)(source);
    if (picked == null || !mounted) return;
    final mime = mimeForFileName(picked.name);
    if (mime == null) {
      _showMessage(l10n.attachmentTypeNotAllowed);
      return;
    }
    if (picked.bytes.length > maxAttachmentBytes) {
      _showMessage(l10n.attachmentTooLarge);
      return;
    }
    setState(() {
      _letter = (
        name: picked.name,
        bytes: picked.bytes,
        mime: mime,
        sha256Hex: sha256.convert(picked.bytes).toString(),
      );
      _letterMissing = false;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _letterDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) setState(() => _letterDate = picked);
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final fieldsValid = _formKey.currentState?.validate() ?? false;
    final letter = _letter;
    setState(() => _letterMissing = letter == null);
    if (!fieldsValid || letter == null) return;

    final reference = _reference.text.trim();
    final ok = await _cubit.record(
      collectedOn: _letterDate,
      amount: normalizeAmount(_amount.text)!,
      reference: reference.isEmpty ? null : reference,
      declaredCollectedTotal: declaredFigureToSave(_declared.text),
      bytes: letter.bytes,
      fileName: letter.name,
      mime: letter.mime,
      sha256Hex: letter.sha256Hex,
    );
    if (!ok || !mounted) return;
    _formKey.currentState?.reset();
    setState(() {
      _amount.clear();
      _reference.clear();
      _declared.clear();
      _letter = null;
      _letterDate = _today();
    });
    _showMessage(l10n.collectionRecorded);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<SiteCollectionCubit, SiteCollectionState>(
      builder: (context, state) => switch (state) {
        SiteCollectionLoading() => const LoadingView(),
        SiteCollectionError(:final failure) => ErrorView(
          message: failureMessage(failure, l10n),
          onRetry: _cubit.load,
        ),
        final SiteCollectionLoaded loaded => _form(context, loaded),
      },
    );
  }

  Widget _form(BuildContext context, SiteCollectionLoaded loaded) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final l10n = AppLocalizations.of(context);
    final busy = loaded.actionInFlight;

    return Form(
      key: _formKey,
      child: ListView(
        padding: EdgeInsets.all(spacing.lg),
        children: [
          if (loaded.sites.length > 1) ...[
            DropdownButtonFormField<String>(
              initialValue: loaded.siteId,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.siteNameLabel),
              items: [
                for (final site in loaded.sites)
                  DropdownMenuItem(value: site.siteId, child: Text(site.siteName)),
              ],
              onChanged: (id) {
                if (id != null) _cubit.selectSite(id);
              },
            ),
            SizedBox(height: spacing.md),
          ],
          Card(
            child: ListTile(
              title: Text(l10n.totalCollected),
              trailing: MoneyText(loaded.totals.collectedTotal, style: theme.textTheme.titleMedium),
            ),
          ),
          SizedBox(height: spacing.md),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.letterDateLabel),
            subtitle: Text(formatDbDate(_letterDate)),
            trailing: const Icon(Icons.calendar_today),
            onTap: busy ? null : _pickDate,
          ),
          SizedBox(height: spacing.md),
          TextFormField(
            key: kLetterAmountKey,
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(labelText: l10n.letterAmountLabel),
            // A site records money it received: positive, as the database's
            // site insert policy requires.
            validator: (value) {
              final amount = normalizeAmount(value ?? '');
              return amount == null || isZeroAmount(amount) ? l10n.certificateAmountInvalid : null;
            },
          ),
          SizedBox(height: spacing.md),
          TextFormField(
            controller: _reference,
            decoration: InputDecoration(labelText: l10n.collectionReferenceLabel),
          ),
          SizedBox(height: spacing.md),
          DeclaredFigureField(
            fieldKey: kLetterDeclaredKey,
            controller: _declared,
            label: l10n.declaredCollectedTotalLabel,
            computed: loaded.totals.collectedTotal,
          ),
          SizedBox(height: spacing.lg),
          Text(l10n.letterAttachmentLabel, style: theme.textTheme.titleSmall),
          if (_letter case final letter?)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                letter.mime == 'application/pdf' ? Icons.picture_as_pdf : Icons.image_outlined,
              ),
              title: Text(letter.name),
            ),
          if (_letterMissing)
            Padding(
              padding: EdgeInsets.symmetric(vertical: spacing.xs),
              child: Text(
                l10n.attachmentRequired,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
              ),
            ),
          Wrap(
            spacing: spacing.sm,
            runSpacing: spacing.sm,
            children: [
              OutlinedButton.icon(
                onPressed: busy ? null : () => _pick(LetterSource.camera),
                icon: const Icon(Icons.camera_alt_outlined),
                label: Text(l10n.attachmentPickCamera),
              ),
              OutlinedButton.icon(
                onPressed: busy ? null : () => _pick(LetterSource.gallery),
                icon: const Icon(Icons.photo_outlined),
                label: Text(l10n.attachmentPickGallery),
              ),
              OutlinedButton.icon(
                key: kLetterPickFileKey,
                onPressed: busy ? null : () => _pick(LetterSource.file),
                icon: const Icon(Icons.attach_file),
                label: Text(l10n.attachmentPickFile),
              ),
            ],
          ),
          SizedBox(height: spacing.lg),
          if (busy) ...[
            const LinearProgressIndicator(),
            SizedBox(height: spacing.xs),
            Text(l10n.attachmentUploading),
            SizedBox(height: spacing.sm),
          ],
          FilledButton(
            key: kLetterSubmitKey,
            onPressed: busy ? null : _submit,
            child: Text(l10n.collectionAddButton),
          ),
          if (loaded.actionError case final error?) ...[
            SizedBox(height: spacing.sm),
            Text(
              entryFailureMessage(error, l10n),
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error),
            ),
          ],
        ],
      ),
    );
  }
}
