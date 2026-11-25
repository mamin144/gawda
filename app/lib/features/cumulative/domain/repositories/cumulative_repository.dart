import '../../../../core/error/result.dart';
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
}
