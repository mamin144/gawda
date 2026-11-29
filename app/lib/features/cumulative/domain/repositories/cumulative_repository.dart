import '../../../../core/error/result.dart';
import '../entities/collection_attachment.dart';
import '../entities/collection_bucket.dart';
import '../entities/quality_grand_total.dart';
import '../entities/site_collection.dart';
import '../entities/site_cumulative_total.dart';
import '../entities/site_opening_balance.dart';

/// Reads and writes the cumulative financial quality layer.
///
/// Every read is scoped by RLS, not by an argument: an admin sees every site, a
/// site user only their own, and no caller passes a site filter to get that.
abstract interface class CumulativeRepository {
  /// One row per non-archived visible site, ordered by site code.
  /// [siteId] narrows it to that site alone.
  Future<Result<List<SiteCumulativeTotal>>> siteTotals({String? siteId});

  /// The grand total over exactly the sites the caller may see. Always one.
  Future<Result<QualityGrandTotal>> grandTotal();

  /// The per-bucket breakdown behind one site's collected figure.
  Future<Result<List<CollectionBucketTotal>>> collectionSummary(String siteId);

  /// The bucket reference data, in display order.
  Future<Result<List<CollectionBucket>>> buckets();

  /// The site's stored history, or null when none has been loaded yet.
  Future<Result<SiteOpeningBalance?>> openingBalance(String siteId);

  /// Stores or replaces the site's history. Admin only.
  Future<Result<SiteOpeningBalance>> saveOpeningBalance(SiteOpeningBalance input);

  /// The site's live receipts, newest first.
  Future<Result<List<SiteCollection>>> collections(String siteId);

  /// Records one receipt. Admin only; `input.id` is ignored.
  Future<Result<SiteCollection>> addCollection(SiteCollection input);

  /// Soft-deletes one receipt, with an audited reason. Admin only.
  Future<Result<void>> deleteCollection(String id, {String? reason});

  /// The live letters attached to one receipt, oldest first.
  Future<Result<List<CollectionAttachment>>> collectionAttachments(String collectionId);

  /// Stores one letter: the bytes first, the row only once they are in the
  /// bucket, so a failed upload leaves nothing behind.
  Future<Result<CollectionAttachment>> uploadCollectionAttachment({
    required String collectionId,
    required String storagePath,
    required List<int> bytes,
    required String fileName,
    required String mime,
    required String sha256Hex,
  });

  /// Records a receipt the site reports, with its mandatory letter, all or
  /// nothing.
  ///
  /// The bytes go to the bucket first; then one database call inserts the
  /// receipt and the letter's row in a single transaction. A failed upload
  /// records nothing, and a refused letter (a duplicate scan) takes the
  /// receipt down with it, so no receipt is ever counted without its letter.
  /// The bucket is chosen by the database, never by the site.
  Future<Result<SiteCollection>> recordSiteCollection({
    required String siteId,
    required DateTime collectedOn,
    required String amount,
    String? reference,
    String? declaredCollectedTotal,
    required String storagePath,
    required List<int> bytes,
    required String fileName,
    required String mime,
    required String sha256Hex,
  });

  /// A signed URL good for five minutes. Never cached: it expires.
  Future<Result<String>> collectionAttachmentUrl(CollectionAttachment attachment);
}
