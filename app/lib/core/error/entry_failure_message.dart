import '../../l10n/gen/app_localizations.dart';
import 'app_failure.dart';
import 'failure_message.dart';

/// [failureMessage] for the site entry forms.
///
/// On an entry form the only unique value a site can collide with is a file's
/// hash (one live row per scan, Q14), so a duplicate says the file is already
/// on record rather than the generic "value already used".
String entryFailureMessage(AppFailure failure, AppLocalizations l10n) => switch (failure) {
  DuplicateFailure() => l10n.attachmentDuplicate,
  _ => failureMessage(failure, l10n),
};
