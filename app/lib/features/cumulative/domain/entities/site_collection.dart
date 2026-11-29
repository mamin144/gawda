import 'package:freezed_annotation/freezed_annotation.dart';

part 'site_collection.freezed.dart';

/// One collection receipt against a site.
///
/// [amount] is exact decimal text and may be negative: a returned receipt is a
/// negative row, which is what the workbook records by hand in its cell
/// comments. Soft-deleted receipts never reach this entity.
///
/// [declaredCollectedTotal] is the cumulative figure the site itself claims to
/// have collected to date, as it typed it. No total reads it: it exists so the
/// admin's review page can show the gap between the site's own arithmetic and
/// the database's. Null when the site declared nothing.
@freezed
abstract class SiteCollection with _$SiteCollection {
  const factory SiteCollection({
    required String id,
    required String siteId,
    required String bucket,
    required String amount,
    required DateTime collectedOn,
    String? reference,
    String? notes,
    String? declaredCollectedTotal,
  }) = _SiteCollection;
}
