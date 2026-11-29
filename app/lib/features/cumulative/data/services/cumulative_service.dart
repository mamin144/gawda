import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Raw access to the cumulative layer: the three reporting functions, the
/// bucket reference table and the two finance tables. Throws Supabase
/// exceptions; the repository maps them to `AppFailure`.
abstract interface class CumulativeService {
  /// `public.site_cumulative_totals(p_site_id)`. A null [siteId] asks for every
  /// site the caller may see.
  Future<List<Map<String, dynamic>>> fetchSiteTotals({String? siteId});

  /// `public.quality_grand_total()`: one row, or none when no site is visible.
  Future<List<Map<String, dynamic>>> fetchGrandTotal();

  /// `public.site_collection_summary(p_site_id)`: one row per bucket.
  Future<List<Map<String, dynamic>>> fetchCollectionSummary(String siteId);

  /// `public.collection_buckets`, in `sort_order`.
  Future<List<Map<String, dynamic>>> fetchBuckets();

  /// The site's row of `public.site_opening_balances`, or null when it has none.
  Future<Map<String, dynamic>?> fetchOpeningBalance(String siteId);

  /// Inserts or replaces the site's opening balance; returns the stored row.
  Future<Map<String, dynamic>> saveOpeningBalance(Map<String, dynamic> values);

  /// The site's receipts that are not soft-deleted, newest first.
  Future<List<Map<String, dynamic>>> fetchCollections(String siteId);

  Future<Map<String, dynamic>> insertCollection(Map<String, dynamic> values);

  /// Soft-deletes through the `delete_site_collection` RPC; the row is kept.
  Future<Map<String, dynamic>> deleteCollection(String id, String? reason);

  /// The live letters attached to one receipt, oldest first.
  Future<List<Map<String, dynamic>>> fetchCollectionAttachments(String collectionId);

  /// Inserts one letter row. `uploaded_by` is never named: its column default
  /// fills it, and the insert grant excludes it.
  Future<Map<String, dynamic>> insertCollectionAttachment(Map<String, dynamic> values);

  /// Uploads a letter's bytes into the private `certificates` bucket.
  Future<void> uploadFile(String storagePath, Uint8List bytes, String mime);

  /// `public.record_site_collection`: the receipt and its letter in one
  /// transaction. Returns the new receipt with its money as text.
  Future<Map<String, dynamic>> recordSiteCollection(Map<String, dynamic> params);

  /// A short lived signed URL for one stored letter.
  Future<String> signedUrl(String storagePath);
}

class SupabaseCumulativeService implements CumulativeService {
  SupabaseCumulativeService(this._client);

  final SupabaseClient _client;

  /// A `numeric` serializes as a JSON number, which cannot carry an exact
  /// decimal, so every money column is read as text — the same cast the
  /// certificates service uses. The reporting functions already return text.
  static const _balanceColumns =
      'site_id, cutoff_date, works_to_cutoff:works_to_cutoff::text, '
      'settled_first:settled_first::text, settled_second:settled_second::text, '
      'source_note';
  static const _collectionColumns =
      'id, site_id, bucket, amount:amount::text, collected_on, reference, notes, '
      'declared_collected_total:declared_collected_total::text';
  static const _collectionAttachmentColumns =
      'id, collection_id, storage_path, file_name, mime, size_bytes, sha256, '
      'uploaded_at';
  static const _bucketColumns = 'code, label_ar, counts_as_collected, sort_order';

  @override
  Future<List<Map<String, dynamic>>> fetchSiteTotals({String? siteId}) async {
    final rows = await _client.rpc<List<dynamic>>(
      'site_cumulative_totals',
      params: {'p_site_id': siteId},
    );
    return rows.cast<Map<String, dynamic>>();
  }

  @override
  Future<List<Map<String, dynamic>>> fetchGrandTotal() async {
    final rows = await _client.rpc<List<dynamic>>('quality_grand_total');
    return rows.cast<Map<String, dynamic>>();
  }

  @override
  Future<List<Map<String, dynamic>>> fetchCollectionSummary(String siteId) async {
    final rows = await _client.rpc<List<dynamic>>(
      'site_collection_summary',
      params: {'p_site_id': siteId},
    );
    return rows.cast<Map<String, dynamic>>();
  }

  @override
  Future<List<Map<String, dynamic>>> fetchBuckets() async {
    final rows = await _client
        .from('collection_buckets')
        .select(_bucketColumns)
        .order('sort_order');
    return rows;
  }

  @override
  Future<Map<String, dynamic>?> fetchOpeningBalance(String siteId) => _client
      .from('site_opening_balances')
      .select(_balanceColumns)
      .eq('site_id', siteId)
      .maybeSingle();

  @override
  Future<Map<String, dynamic>> saveOpeningBalance(Map<String, dynamic> values) =>
      _client.from('site_opening_balances').upsert(values).select(_balanceColumns).single();

  @override
  Future<List<Map<String, dynamic>>> fetchCollections(String siteId) async {
    final rows = await _client
        .from('site_collections')
        .select(_collectionColumns)
        .eq('site_id', siteId)
        .isFilter('deleted_at', null)
        .order('collected_on', ascending: false);
    return rows;
  }

  @override
  Future<Map<String, dynamic>> insertCollection(Map<String, dynamic> values) =>
      _client.from('site_collections').insert(values).select(_collectionColumns).single();

  @override
  Future<Map<String, dynamic>> deleteCollection(String id, String? reason) =>
      _client.rpc<Map<String, dynamic>>(
        'delete_site_collection',
        params: {'p_id': id, 'p_reason': reason},
      );

  @override
  Future<List<Map<String, dynamic>>> fetchCollectionAttachments(
    String collectionId,
  ) async {
    final rows = await _client
        .from('collection_attachments')
        .select(_collectionAttachmentColumns)
        .eq('collection_id', collectionId)
        .isFilter('deleted_at', null)
        .order('uploaded_at', ascending: true);
    return rows;
  }

  @override
  Future<Map<String, dynamic>> insertCollectionAttachment(
    Map<String, dynamic> values,
  ) => _client
      .from('collection_attachments')
      .insert(values)
      .select(_collectionAttachmentColumns)
      .single();

  /// The letter shares the certificates bucket with the certificate scans, so
  /// this is the same call `CertificatesService.uploadFile` makes. `upsert` is
  /// false: a path is written once, and the table's unique `storage_path`
  /// agrees.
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
  Future<Map<String, dynamic>> recordSiteCollection(Map<String, dynamic> params) async {
    final rows = await _client.rpc<List<dynamic>>('record_site_collection', params: params);
    return Map<String, dynamic>.from(rows.single as Map);
  }

  @override
  Future<String> signedUrl(String storagePath) =>
      _client.storage.from('certificates').createSignedUrl(storagePath, 60 * 5);
}
