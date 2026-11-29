import '../../../certificates/domain/entities/certificate_status.dart';

/// Read-only projections of the period aggregates. Plain immutable classes,
/// not freezed: each is one RPC row, so a generated pair per class buys nothing.

int _count(Object? value) => switch (value) {
  final int count => count,
  final num count => count.toInt(),
  _ => throw FormatException('dashboard: unexpected count ${value.runtimeType}', value),
};

/// Money crosses the wire as text (the SQL casts it). A number here means a
/// cast was dropped, and a silent `num` would round; fail loudly instead.
String _money(Object? value) => switch (value) {
  final String text => text,
  _ => throw FormatException(
    'dashboard: money must arrive as text, got ${value.runtimeType}',
    value,
  ),
};

/// A PostgREST `date` carries no time: read as UTC midnight.
DateTime _date(Object? value) => switch (value) {
  final String text => DateTime.parse('${text}T00:00:00Z'),
  _ => throw FormatException('dashboard: unexpected date ${value.runtimeType}', value),
};

/// One site's certificates for one period: how many, and the sum of their
/// entered amounts, computed in PostgreSQL.
final class SitePeriodTotal {
  const SitePeriodTotal({
    required this.siteId,
    required this.siteCode,
    required this.siteName,
    required this.certificateCount,
    required this.totalAmount,
  });

  factory SitePeriodTotal.fromJson(Map<String, dynamic> json) => SitePeriodTotal(
    siteId: json['site_id'] as String,
    siteCode: json['site_code'] as String,
    siteName: json['site_name'] as String,
    certificateCount: _count(json['certificate_count']),
    totalAmount: _money(json['total_amount']),
  );

  final String siteId;
  final String siteCode;
  final String siteName;
  final int certificateCount;

  /// Exact decimal text; never parsed.
  final String totalAmount;

  @override
  bool operator ==(Object other) =>
      other is SitePeriodTotal &&
      other.siteId == siteId &&
      other.siteCode == siteCode &&
      other.siteName == siteName &&
      other.certificateCount == certificateCount &&
      other.totalAmount == totalAmount;

  @override
  int get hashCode => Object.hash(siteId, siteCode, siteName, certificateCount, totalAmount);
}

/// How many certificates sit in one status for the period.
final class StatusCount {
  const StatusCount({required this.status, required this.count});

  factory StatusCount.fromJson(Map<String, dynamic> json) => StatusCount(
    status: CertificateStatus.fromDb(json['status'] as String),
    count: _count(json['certificate_count']),
  );

  final CertificateStatus status;
  final int count;

  @override
  bool operator ==(Object other) =>
      other is StatusCount && other.status == status && other.count == count;

  @override
  int get hashCode => Object.hash(status, count);
}

/// Why a site is late for a period (owner, Q26).
enum Lateness {
  /// Nothing past a draft by the due day.
  notSubmitted,

  /// Submitted, but after the due day.
  submittedLate;

  static Lateness fromDb(String value) => switch (value) {
    'not_submitted' => Lateness.notSubmitted,
    'submitted_late' => Lateness.submittedLate,
    _ => throw FormatException('dashboard: unknown lateness $value'),
  };
}

/// A site late for a half-month period: information for the owner, never a
/// block. The due day is the 18th for the first half and the 3rd of the next
/// month for the second, compared in Cairo time by the database.
final class PeriodLateness {
  const PeriodLateness({
    required this.siteId,
    required this.siteCode,
    required this.siteName,
    required this.dueOn,
    required this.lateness,
    required this.submittedAt,
    required this.hasDraft,
  });

  factory PeriodLateness.fromJson(Map<String, dynamic> json) => PeriodLateness(
    siteId: json['site_id'] as String,
    siteCode: json['site_code'] as String,
    siteName: json['site_name'] as String,
    dueOn: _date(json['due_on']),
    lateness: Lateness.fromDb(json['lateness'] as String),
    submittedAt: switch (json['submitted_at']) {
      final String text => DateTime.parse(text).toUtc(),
      _ => null,
    },
    hasDraft: json['has_draft'] as bool,
  );

  final String siteId;
  final String siteCode;
  final String siteName;
  final DateTime dueOn;
  final Lateness lateness;
  final DateTime? submittedAt;

  /// A draft exists but was never submitted.
  final bool hasDraft;

  @override
  bool operator ==(Object other) =>
      other is PeriodLateness &&
      other.siteId == siteId &&
      other.siteCode == siteCode &&
      other.siteName == siteName &&
      other.dueOn == dueOn &&
      other.lateness == lateness &&
      other.submittedAt == submittedAt &&
      other.hasDraft == hasDraft;

  @override
  int get hashCode =>
      Object.hash(siteId, siteCode, siteName, dueOn, lateness, submittedAt, hasDraft);
}
