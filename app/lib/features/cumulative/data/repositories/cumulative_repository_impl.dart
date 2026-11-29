import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error/app_failure.dart';
import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/collection_attachment.dart';
import '../../domain/entities/collection_bucket.dart';
import '../../domain/entities/quality_grand_total.dart';
import '../../domain/entities/site_collection.dart';
import '../../domain/entities/site_cumulative_total.dart';
import '../../domain/entities/site_opening_balance.dart';
import '../../domain/repositories/cumulative_repository.dart';
import '../services/cumulative_service.dart';

/// Reads one money figure exactly as it arrived.
///
/// The reporting functions already cast every figure to `text` and the table
/// reads ask for `amount::text`, so the string branch is the normal path. A
/// `num` is still accepted: PostgREST serializes `numeric` as a JSON number,
/// and one forgotten cast would otherwise crash a screen at runtime. Two
/// decimals is what every money column stores.
String cumulativeMoneyFromJson(Object? value) => switch (value) {
  final String text => text,
  final num number => number.toStringAsFixed(2),
  _ => throw FormatException('cumulative: unexpected money ${value.runtimeType}', value),
};

/// A PostgREST `date` carries no time. Dart's `DateTime ==` compares `isUtc` as
/// well as the instant, so a date is read as UTC midnight and stays comparable
/// with `DateTime.utc(...)`.
DateTime _dateFromJson(Object? value) => switch (value) {
  final String text => DateTime.parse('${text}T00:00:00Z'),
  _ => throw FormatException('cumulative: unexpected date ${value.runtimeType}', value),
};

/// A `bigint` count arrives as a JSON number.
int _countFromJson(Object? value) => switch (value) {
  final int count => count,
  final num count => count.toInt(),
  _ => throw FormatException('cumulative: unexpected count ${value.runtimeType}', value),
};

String _dateToJson(DateTime value) {
  final utc = value.toUtc();
  final month = utc.month.toString().padLeft(2, '0');
  final day = utc.day.toString().padLeft(2, '0');
  return '${utc.year}-$month-$day';
}

/// What a caller who can see no site gets: a real total of zeros, so the
/// dashboard shows the three numbers instead of an error.
const _emptyGrandTotal = QualityGrandTotal(
  siteCount: 0,
  testsTotal: '0',
  collectedTotal: '0',
  remaining: '0',
  testsPending: '0',
  testsTotalInclusive: '0',
  remainingInclusive: '0',
);

SiteCumulativeTotal _totalFromRow(Map<String, dynamic> row) => SiteCumulativeTotal(
  siteId: row['site_id'] as String,
  siteCode: row['site_code'] as String,
  siteName: row['site_name'] as String,
  openingSettled: cumulativeMoneyFromJson(row['opening_settled']),
  openingUnsettled: cumulativeMoneyFromJson(row['opening_unsettled']),
  testsSinceCutoff: cumulativeMoneyFromJson(row['tests_since_cutoff']),
  testsPending: cumulativeMoneyFromJson(row['tests_pending']),
  collectedSinceCutoff: cumulativeMoneyFromJson(row['collected_since_cutoff']),
  testsTotal: cumulativeMoneyFromJson(row['tests_total']),
  collectedTotal: cumulativeMoneyFromJson(row['collected_total']),
  remaining: cumulativeMoneyFromJson(row['remaining']),
  testsTotalInclusive: cumulativeMoneyFromJson(row['tests_total_inclusive']),
  remainingInclusive: cumulativeMoneyFromJson(row['remaining_inclusive']),
);

QualityGrandTotal _grandTotalFromRow(Map<String, dynamic> row) => QualityGrandTotal(
  siteCount: _countFromJson(row['site_count']),
  testsTotal: cumulativeMoneyFromJson(row['tests_total']),
  collectedTotal: cumulativeMoneyFromJson(row['collected_total']),
  remaining: cumulativeMoneyFromJson(row['remaining']),
  testsPending: cumulativeMoneyFromJson(row['tests_pending']),
  testsTotalInclusive: cumulativeMoneyFromJson(row['tests_total_inclusive']),
  remainingInclusive: cumulativeMoneyFromJson(row['remaining_inclusive']),
);

CollectionBucketTotal _bucketTotalFromRow(Map<String, dynamic> row) => CollectionBucketTotal(
  bucket: row['bucket'] as String,
  labelAr: row['label_ar'] as String,
  countsAsCollected: row['counts_as_collected'] as bool,
  receiptCount: _countFromJson(row['receipt_count']),
  bucketTotal: cumulativeMoneyFromJson(row['bucket_total']),
);

CollectionBucket _bucketFromRow(Map<String, dynamic> row) => CollectionBucket(
  code: row['code'] as String,
  labelAr: row['label_ar'] as String,
  countsAsCollected: row['counts_as_collected'] as bool,
  sortOrder: _countFromJson(row['sort_order']),
);

SiteOpeningBalance _openingBalanceFromRow(Map<String, dynamic> row) => SiteOpeningBalance(
  siteId: row['site_id'] as String,
  cutoffDate: _dateFromJson(row['cutoff_date']),
  worksToCutoff: cumulativeMoneyFromJson(row['works_to_cutoff']),
  settledFirst: cumulativeMoneyFromJson(row['settled_first']),
  settledSecond: cumulativeMoneyFromJson(row['settled_second']),
  sourceNote: row['source_note'] as String?,
);

SiteCollection _collectionFromRow(Map<String, dynamic> row) => SiteCollection(
  id: row['id'] as String,
  siteId: row['site_id'] as String,
  bucket: row['bucket'] as String,
  amount: cumulativeMoneyFromJson(row['amount']),
  collectedOn: _dateFromJson(row['collected_on']),
  reference: row['reference'] as String?,
  notes: row['notes'] as String?,
  declaredCollectedTotal: row['declared_collected_total'] == null
      ? null
      : cumulativeMoneyFromJson(row['declared_collected_total']),
);

CollectionAttachment _collectionAttachmentFromRow(Map<String, dynamic> row) => CollectionAttachment(
  id: row['id'] as String,
  collectionId: row['collection_id'] as String,
  storagePath: row['storage_path'] as String,
  fileName: row['file_name'] as String,
  mime: row['mime'] as String,
  sizeBytes: _countFromJson(row['size_bytes']),
  sha256: row['sha256'] as String,
  uploadedAt: DateTime.parse(row['uploaded_at'] as String).toUtc(),
);

/// Storage speaks its own exception type, which carries an HTTP status rather
/// than a Postgres code. Everything else goes through the shared mapper.
AppFailure _mapUploadError(Object error) {
  if (error is StorageException) {
    return ServerFailure(
      code: error.statusCode ?? 'storage_error',
      message: error.message,
    );
  }
  return mapExceptionToFailure(error);
}

Future<Result<T>> _guard<T>(
  Future<T> Function() body, {
  AppFailure Function(Object error) mapError = mapExceptionToFailure,
}) async {
  try {
    return Right(await body());
  } catch (error) {
    return Left(mapError(error));
  }
}

/// The cumulative layer over [CumulativeService]. Nothing is summed here: every
/// figure is the database's own, carried as exact decimal text.
class CumulativeRepositoryImpl implements CumulativeRepository {
  CumulativeRepositoryImpl(this._service);

  final CumulativeService _service;

  @override
  Future<Result<List<SiteCumulativeTotal>>> siteTotals({String? siteId}) => _guard(() async {
    final rows = await _service.fetchSiteTotals(siteId: siteId);
    return rows.map(_totalFromRow).toList();
  });

  @override
  Future<Result<QualityGrandTotal>> grandTotal() => _guard(() async {
    final rows = await _service.fetchGrandTotal();
    if (rows.isEmpty) return _emptyGrandTotal;
    return _grandTotalFromRow(rows.first);
  });

  @override
  Future<Result<List<CollectionBucketTotal>>> collectionSummary(String siteId) => _guard(() async {
    final rows = await _service.fetchCollectionSummary(siteId);
    return rows.map(_bucketTotalFromRow).toList();
  });

  @override
  Future<Result<List<CollectionBucket>>> buckets() => _guard(() async {
    final rows = await _service.fetchBuckets();
    return rows.map(_bucketFromRow).toList();
  });

  @override
  Future<Result<SiteOpeningBalance?>> openingBalance(String siteId) => _guard(() async {
    final row = await _service.fetchOpeningBalance(siteId);
    return row == null ? null : _openingBalanceFromRow(row);
  });

  @override
  Future<Result<SiteOpeningBalance>> saveOpeningBalance(SiteOpeningBalance input) =>
      _guard(() async {
        final row = await _service.saveOpeningBalance({
          'site_id': input.siteId,
          'cutoff_date': _dateToJson(input.cutoffDate),
          'works_to_cutoff': input.worksToCutoff,
          'settled_first': input.settledFirst,
          'settled_second': input.settledSecond,
          'source_note': input.sourceNote,
        });
        return _openingBalanceFromRow(row);
      });

  @override
  Future<Result<List<SiteCollection>>> collections(String siteId) => _guard(() async {
    final rows = await _service.fetchCollections(siteId);
    return rows.map(_collectionFromRow).toList();
  });

  @override
  Future<Result<SiteCollection>> addCollection(SiteCollection input) => _guard(() async {
    final row = await _service.insertCollection({
      'site_id': input.siteId,
      'bucket': input.bucket,
      'amount': input.amount,
      'collected_on': _dateToJson(input.collectedOn),
      'reference': input.reference,
      'notes': input.notes,
      if (input.declaredCollectedTotal != null)
        'declared_collected_total': input.declaredCollectedTotal,
    });
    return _collectionFromRow(row);
  });

  @override
  Future<Result<void>> deleteCollection(String id, {String? reason}) => _guard<void>(() async {
    await _service.deleteCollection(id, reason);
  });

  @override
  Future<Result<List<CollectionAttachment>>> collectionAttachments(
    String collectionId,
  ) => _guard(() async {
    final rows = await _service.fetchCollectionAttachments(collectionId);
    return rows.map(_collectionAttachmentFromRow).toList();
  });

  /// The bytes go to the bucket first. A row whose file never arrived would
  /// point at nothing, and the site user has no delete path to clean it up.
  @override
  Future<Result<CollectionAttachment>> uploadCollectionAttachment({
    required String collectionId,
    required String storagePath,
    required List<int> bytes,
    required String fileName,
    required String mime,
    required String sha256Hex,
  }) => _guard(() async {
    await _service.uploadFile(storagePath, Uint8List.fromList(bytes), mime);
    final row = await _service.insertCollectionAttachment({
      'collection_id': collectionId,
      'storage_path': storagePath,
      'file_name': fileName,
      'mime': mime,
      'size_bytes': bytes.length,
      'sha256': sha256Hex,
    });
    return _collectionAttachmentFromRow(row);
  }, mapError: _mapUploadError);

  @override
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
  }) => _guard(() async {
    await _service.uploadFile(storagePath, Uint8List.fromList(bytes), mime);
    final row = await _service.recordSiteCollection({
      'p_site_id': siteId,
      'p_collected_on': _dateToJson(collectedOn),
      'p_amount': amount,
      'p_reference': reference,
      'p_declared_collected_total': declaredCollectedTotal,
      'p_storage_path': storagePath,
      'p_file_name': fileName,
      'p_mime': mime,
      'p_size_bytes': bytes.length,
      'p_sha256': sha256Hex,
    });
    return _collectionFromRow(row);
  }, mapError: _mapUploadError);

  @override
  Future<Result<String>> collectionAttachmentUrl(CollectionAttachment attachment) =>
      _guard(() => _service.signedUrl(attachment.storagePath));
}
