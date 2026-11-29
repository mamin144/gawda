import 'package:fpdart/fpdart.dart';

import '../../../../core/error/result.dart';
import '../certificate_periods.dart';
import '../entities/attachment.dart';
import '../entities/attachment_kind.dart';
import '../entities/certificate.dart';
import '../entities/certificate_status.dart';

/// Site-user and admin access to certificates. RLS, DB guards and the
/// `finalize-certificate` Edge Function enforce authorization and business
/// rules; failures come back as [Result] lefts.
abstract interface class CertificatesRepository {
  /// Certificates visible to the caller for [siteId] (RLS-filtered).
  Future<Result<List<Certificate>>> listForSite(String siteId);

  /// Certificates across every site the caller may read, filtered and paged
  /// server-side. A null [siteIds] means no site filter.
  Future<Result<List<Certificate>>> listAll({
    List<String>? siteIds,
    int? year,
    int? month,
    int? half,
    CertificateStatus? status,
    CertificateSort sort = CertificateSort.newestByDate,
    int limit = 100,
    int offset = 0,
  });

  Future<Result<Certificate>> getById(String id);

  /// Creates a draft certificate for [siteId] in the period derived from
  /// [certificateDate].
  Future<Result<Certificate>> createDraft({
    required String siteId,
    required DateTime certificateDate,
    required String amount,
    String? notes,
    String? declaredTestsTotal,
  });

  Future<Result<Certificate>> updateDraft(
    String id, {
    DateTime? certificateDate,
    String? amount,
    String? notes,
    String? declaredTestsTotal,
  });

  /// Soft-deletes a draft/returned certificate (`delete_certificate` RPC).
  Future<Result<Unit>> delete(String id);

  /// Soft-deletes an attachment of a draft/returned certificate
  /// (`remove_attachment` RPC). The storage object is kept.
  Future<Result<Unit>> removeAttachment(String id);

  /// Submits a draft/returned certificate for review.
  Future<Result<Certificate>> submit(String id);

  /// Admin: moves an in-review certificate to awaiting signature.
  Future<Result<Certificate>> approveForSigning(String id);

  /// Admin: returns an in-review certificate with a required [note].
  Future<Result<Certificate>> returnWithNote(String id, String note);

  /// Admin: reopens an approved certificate with a required [reason]. The
  /// reason is recorded in the audit log only.
  Future<Result<Certificate>> reopen(String id, String reason);

  Future<Result<List<Attachment>>> listAttachments(String certificateId);

  /// Uploads [bytes] as an attachment of [certificateId]. Duplicate detection
  /// (SHA-256) is the caller's responsibility before calling.
  Future<Result<Attachment>> uploadAttachment({
    required String certificateId,
    required AttachmentKind kind,
    required List<int> bytes,
    required String fileName,
    required String mime,
    required String sha256Hex,
    required String storagePath,
  });

  Future<Result<String>> signedUrl(String storagePath);

  /// Finalizes an awaiting-signature certificate through the Edge Function.
  Future<Result<Certificate>> finalize({
    required String certificateId,
    required String actorId,
  });
}
