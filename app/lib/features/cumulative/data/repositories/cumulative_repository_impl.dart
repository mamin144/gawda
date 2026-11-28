import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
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
);

Future<Result<T>> _guard<T>(Future<T> Function() body) async {
  try {
    return Right(await body());
  } catch (error) {
    return Left(mapExceptionToFailure(error));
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
    });
    return _collectionFromRow(row);
  });

  @override
  Future<Result<void>> deleteCollection(String id, {String? reason}) => _guard<void>(() async {
    await _service.deleteCollection(id, reason);
  });
}
