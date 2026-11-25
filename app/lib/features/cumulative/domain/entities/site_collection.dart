import 'package:freezed_annotation/freezed_annotation.dart';

part 'site_collection.freezed.dart';

/// One collection receipt against a site.
///
/// [amount] is exact decimal text and may be negative: a returned receipt is a
/// negative row, which is what the workbook records by hand in its cell
/// comments. Soft-deleted receipts never reach this entity.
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
  }) = _SiteCollection;
}
