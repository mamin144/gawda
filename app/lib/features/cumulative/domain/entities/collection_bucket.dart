import 'package:freezed_annotation/freezed_annotation.dart';

part 'collection_bucket.freezed.dart';

/// A collection bucket from `public.collection_buckets`: one of the workbook's
/// own collected columns.
///
/// Whether a bucket counts toward the collected total is data, not code
/// ([countsAsCollected]), because the workbook itself treats `فائض عام`
/// inconsistently.
@freezed
abstract class CollectionBucket with _$CollectionBucket {
  const factory CollectionBucket({
    required String code,
    required String labelAr,
    required bool countsAsCollected,
    required int sortOrder,
  }) = _CollectionBucket;
}

/// One line of the breakdown behind a site's collected figure, as
/// `public.site_collection_summary` returns it.
///
/// Every bucket appears, including the ones with no receipt, so a difference
/// can be chased to a bucket. [bucketTotal] is exact decimal text.
@freezed
abstract class CollectionBucketTotal with _$CollectionBucketTotal {
  const factory CollectionBucketTotal({
    required String bucket,
    required String labelAr,
    required bool countsAsCollected,
    required int receiptCount,
    required String bucketTotal,
  }) = _CollectionBucketTotal;
}
