import '../../l10n/gen/app_localizations.dart';
import 'app_failure.dart';

/// Generic localized message for [failure], shared by admin screens.
/// Screens that know a more specific meaning (e.g. a duplicate site code)
/// show their own field-level message instead.
String failureMessage(AppFailure failure, AppLocalizations l10n) => switch (failure) {
  InvalidCredentialsFailure() => l10n.errorInvalidCredentials,
  NetworkFailure() => l10n.errorNetwork,
  AccountInactiveFailure() => l10n.errorAccountInactive,
  NoSessionFailure() => l10n.errorSessionExpired,
  ServerFailure() => l10n.errorServer,
  DuplicateFailure() => l10n.errorDuplicate,
  ForbiddenFailure() => l10n.errorForbidden,
  BusinessRuleFailure(code: 'has_sites') => l10n.errorHasSites,
  BusinessRuleFailure(code: 'already_deleted') => l10n.errorAlreadyDeleted,
  BusinessRuleFailure(code: 'invalid_transition') => l10n.errorInvalidTransition,
  BusinessRuleFailure(code: 'not_found') => l10n.errorNotFound,
  BusinessRuleFailure(code: 'amount_zero') => l10n.errorAmountZero,
  BusinessRuleFailure(code: 'settled_exceeds_works') => l10n.errorSettledExceedsWorks,
  BusinessRuleFailure(code: 'return_note_required') => l10n.errorReturnNoteRequired,
  BusinessRuleFailure(code: 'reopen_reason_required') => l10n.errorReopenReasonRequired,
  BusinessRuleFailure() => l10n.errorBusinessRule,
  UnexpectedFailure() => l10n.errorUnexpected,
};
