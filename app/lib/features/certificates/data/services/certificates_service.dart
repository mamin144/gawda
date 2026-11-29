import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/certificate_periods.dart';
import '../../domain/entities/certificate_status.dart';

/// Raw access to `public.certificates`, `public.attachments` and the private
/// `certificates` storage bucket. Throws Supabase exceptions; the repository
/// maps them to `AppFailure`.
abstract interface class CertificatesService {
  Future<List<Map<String, dynamic>>> fetchForSite(String siteId);

  /// Certificates across every site the caller may read (RLS-filtered), with
  /// server-side filtering, sorting and paging.
  Future<List<Map<String, dynamic>>> fetchAll({
    List<String>? siteIds,
    int? year,
    int? month,
    int? half,
    CertificateStatus? status,
    CertificateSort sort = CertificateSort.newestByDate,
    int limit = 100,
    int offset = 0,
  });
  Future<Map<String, dynamic>> fetchById(String id);
  Future<Map<String, dynamic>> insertCertificate(Map<String, dynamic> values);
  Future<Map<String, dynamic>> updateCertificate(String id, Map<String, dynamic> values);

  /// Soft-deletes through the `delete_certificate` RPC (draft/returned only).
  Future<Map<String, dynamic>> deleteCertificate(String id);

  Future<Map<String, dynamic>> submitCertificate(String id);

  /// Moves an in-review certificate to awaiting signature
  /// (`approve_for_signing` RPC).
  Future<Map<String, dynamic>> approveCertificateForSigning(String id);

  /// Returns an in-review certificate to the site user with [note]
  /// (`return_certificate` RPC).
  Future<Map<String, dynamic>> returnCertificate(String id, String note);

  /// Reopens an approved certificate with [reason] (`reopen_certificate` RPC).
  Future<Map<String, dynamic>> reopenCertificate(String id, String reason);

  /// Attachments of [certificateId] that are not soft-deleted.
  Future<List<Map<String, dynamic>>> fetchAttachments(String certificateId);
  Future<Map<String, dynamic>> insertAttachment(Map<String, dynamic> values);

  /// Soft-deletes through the `remove_attachment` RPC; the object is kept.
  Future<Map<String, dynamic>> removeAttachment(String id);

  /// Uploads [bytes] to [storagePath] in the private `certificates` bucket.
  Future<void> uploadFile(String storagePath, Uint8List bytes, String mime);

  /// Returns a short-lived signed URL for [storagePath].
  Future<String> signedUrl(String storagePath);

  /// Invokes the `finalize-certificate` Edge Function.
  Future<Map<String, dynamic>> finalizeCertificate(String certificateId);
}

class SupabaseCertificatesService implements CertificatesService {
  SupabaseCertificatesService(this._client);

  final SupabaseClient _client;

  static const certColumns =
      'id, site_id, certificate_date, period_year, period_month, period_half, '
      'amount:amount::text, declared_tests_total:declared_tests_total::text, '
      'notes, status, return_note, created_by, submitted_at, locked_at, '
      'deleted_at, created_at, updated_at';
  static const _attColumns =
      'id, certificate_id, kind, storage_path, file_name, mime, size_bytes, '
      'sha256, uploaded_by, uploaded_at, deleted_at, deleted_by, delete_reason';

  @override
  Future<List<Map<String, dynamic>>> fetchForSite(String siteId) async {
    final rows = await _client
        .from('certificates')
        .select(certColumns)
        .eq('site_id', siteId)
        .isFilter('deleted_at', null)
        .order('created_at', ascending: false);
    return rows.cast<Map<String, dynamic>>();
  }

  @override
  Future<List<Map<String, dynamic>>> fetchAll({
    List<String>? siteIds,
    int? year,
    int? month,
    int? half,
    CertificateStatus? status,
    CertificateSort sort = CertificateSort.newestByDate,
    int limit = 100,
    int offset = 0,
  }) async {
    var query = _client.from('certificates').select(certColumns).isFilter('deleted_at', null);
    if (siteIds != null) query = query.inFilter('site_id', siteIds);
    if (year != null) query = query.eq('period_year', year);
    if (month != null) query = query.eq('period_month', month);
    if (half != null) query = query.eq('period_half', half);
    if (status != null) query = query.eq('status', status.toDb());
    final sorted = switch (sort) {
      CertificateSort.newestByDate =>
        query.order('certificate_date', ascending: false).order('created_at', ascending: false),
      CertificateSort.oldestBySubmission =>
        query.order('submitted_at', ascending: true).order('created_at', ascending: true),
    };
    final rows = await sorted.range(offset, offset + limit - 1);
    return rows.cast<Map<String, dynamic>>();
  }

  @override
  Future<Map<String, dynamic>> fetchById(String id) async {
    final row = await _client.from('certificates').select(certColumns).eq('id', id).single();
    return row;
  }

  @override
  Future<Map<String, dynamic>> insertCertificate(Map<String, dynamic> values) async {
    final row = await _client.from('certificates').insert(values).select(certColumns).single();
    return row;
  }

  @override
  Future<Map<String, dynamic>> updateCertificate(String id, Map<String, dynamic> values) async {
    final row = await _client
        .from('certificates')
        .update(values)
        .eq('id', id)
        .select(certColumns)
        .single();
    return row;
  }

  @override
  Future<Map<String, dynamic>> deleteCertificate(String id) =>
      _client.rpc<Map<String, dynamic>>('delete_certificate', params: {'p_id': id});

  @override
  Future<Map<String, dynamic>> submitCertificate(String id) async {
    final row = await _client.rpc<Map<String, dynamic>>('submit_certificate', params: {'p_id': id});
    return row;
  }

  @override
  Future<Map<String, dynamic>> approveCertificateForSigning(String id) =>
      _client.rpc<Map<String, dynamic>>('approve_for_signing', params: {'p_id': id});

  @override
  Future<Map<String, dynamic>> returnCertificate(String id, String note) =>
      _client.rpc<Map<String, dynamic>>(
        'return_certificate',
        params: {'p_id': id, 'p_note': note},
      );

  @override
  Future<Map<String, dynamic>> reopenCertificate(String id, String reason) =>
      _client.rpc<Map<String, dynamic>>(
        'reopen_certificate',
        params: {'p_id': id, 'p_reason': reason},
      );

  @override
  Future<List<Map<String, dynamic>>> fetchAttachments(String certificateId) async {
    final rows = await _client
        .from('attachments')
        .select(_attColumns)
        .eq('certificate_id', certificateId)
        .isFilter('deleted_at', null)
        .order('uploaded_at', ascending: true);
    return rows.cast<Map<String, dynamic>>();
  }

  @override
  Future<Map<String, dynamic>> insertAttachment(Map<String, dynamic> values) async {
    final row = await _client.from('attachments').insert(values).select(_attColumns).single();
    return row;
  }

  @override
  Future<Map<String, dynamic>> removeAttachment(String id) =>
      _client.rpc<Map<String, dynamic>>('remove_attachment', params: {'p_id': id});

  @override
  Future<void> uploadFile(String storagePath, Uint8List bytes, String mime) async {
    await _client.storage
        .from('certificates')
        .uploadBinary(
          storagePath,
          bytes,
          fileOptions: FileOptions(contentType: mime, upsert: false),
        );
  }

  @override
  Future<String> signedUrl(String storagePath) async {
    return _client.storage.from('certificates').createSignedUrl(storagePath, 60 * 5);
  }

  @override
  Future<Map<String, dynamic>> finalizeCertificate(String certificateId) async {
    final response = await _client.functions.invoke(
      'finalize-certificate',
      body: {'certificate_id': certificateId},
    );
    final data = response.data;
    if (data is Map<String, dynamic>) return data;
    throw FormatException('finalize-certificate: unexpected response body', data);
  }
}
