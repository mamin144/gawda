import '../../../l10n/gen/app_localizations.dart';

/// Entities the audit viewer can filter by, in chip order.
const List<String> kAuditEntities = ['certificate', 'attachment', 'site', 'profile'];

/// Arabic label for an audit entity. Unknown values fall back to the raw
/// string so a server-side addition still renders instead of throwing.
String auditEntityLabel(String entity, AppLocalizations l10n) => switch (entity) {
  'certificate' => l10n.auditEntityCertificate,
  'attachment' => l10n.auditEntityAttachment,
  'site' => l10n.auditEntitySite,
  'profile' => l10n.auditEntityProfile,
  _ => entity,
};

/// Arabic label for an audit action. Unknown values fall back to the raw
/// string so a new action still renders instead of throwing.
String auditActionLabel(String action, AppLocalizations l10n) => switch (action) {
  'submit_certificate' => l10n.auditActionSubmitCertificate,
  'return_certificate' => l10n.auditActionReturnCertificate,
  'approve_for_signing' => l10n.auditActionApproveForSigning,
  'reopen_certificate' => l10n.auditActionReopenCertificate,
  'delete_certificate' => l10n.auditActionDeleteCertificate,
  'finalize_with_signed_copy' => l10n.auditActionFinalizeWithSignedCopy,
  'remove_attachment' => l10n.auditActionRemoveAttachment,
  'record_initial_file_deleted' => l10n.auditActionRecordInitialFileDeleted,
  'site_created' => l10n.auditActionSiteCreated,
  'site_updated' => l10n.auditActionSiteUpdated,
  'profile_updated' => l10n.auditActionProfileUpdated,
  'audit_user_created' => l10n.auditActionAuditUserCreated,
  'user_site_added' => l10n.auditActionUserSiteAdded,
  'user_site_removed' => l10n.auditActionUserSiteRemoved,
  _ => action,
};

/// Arabic label for a changed column. Unknown columns fall back to the raw
/// name so a new column still renders instead of showing nothing.
String auditFieldLabel(String field, AppLocalizations l10n) => switch (field) {
  'id' => l10n.auditFieldId,
  'status' => l10n.auditFieldStatus,
  'return_note' => l10n.auditFieldReturnNote,
  'deleted_at' => l10n.auditFieldDeletedAt,
  'delete_reason' => l10n.auditFieldDeleteReason,
  'site_id' => l10n.auditFieldSiteId,
  'site_ids' => l10n.auditFieldSiteIds,
  'certificate_id' => l10n.auditFieldCertificateId,
  'storage_path' => l10n.auditFieldStoragePath,
  'sha256' => l10n.auditFieldSha256,
  'role' => l10n.auditFieldRole,
  'full_name' => l10n.auditFieldFullName,
  'is_active' => l10n.auditFieldIsActive,
  'code' => l10n.auditFieldCode,
  'name' => l10n.auditFieldName,
  'archived_at' => l10n.auditFieldArchivedAt,
  'created_at' => l10n.auditFieldCreatedAt,
  'updated_at' => l10n.auditFieldUpdatedAt,
  'amount' => l10n.auditFieldAmount,
  'certificate_date' => l10n.auditFieldCertificateDate,
  'notes' => l10n.auditFieldNotes,
  'submitted_at' => l10n.auditFieldSubmittedAt,
  'locked_at' => l10n.auditFieldLockedAt,
  'kind' => l10n.auditFieldKind,
  _ => field,
};
