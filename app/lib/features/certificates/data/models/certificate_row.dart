import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/certificate.dart';
import '../../domain/entities/certificate_status.dart';

part 'certificate_row.freezed.dart';
part 'certificate_row.g.dart';

@freezed
abstract class CertificateRow with _$CertificateRow {
  const factory CertificateRow({
    required String id,
    @JsonKey(name: 'site_id') required String siteId,
    @JsonKey(name: 'certificate_date') required DateTime certificateDate,
    @JsonKey(name: 'period_year') required int periodYear,
    @JsonKey(name: 'period_month') required int periodMonth,
    @JsonKey(name: 'period_half') required int periodHalf,
    @JsonKey(fromJson: certificateAmountFromJson) required String amount,
    @JsonKey(name: 'declared_tests_total', fromJson: nullableCertificateAmountFromJson)
    String? declaredTestsTotal,
    String? notes,
    required String status,
    @JsonKey(name: 'return_note') String? returnNote,
    @JsonKey(name: 'created_by') required String createdBy,
    @JsonKey(name: 'submitted_at') DateTime? submittedAt,
    @JsonKey(name: 'locked_at') DateTime? lockedAt,
    @JsonKey(name: 'deleted_at') DateTime? deletedAt,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
  }) = _CertificateRow;

  factory CertificateRow.fromJson(Map<String, dynamic> json) => _$CertificateRowFromJson(json);
}

extension CertificateRowMapping on CertificateRow {
  Certificate toDomain() => Certificate(
    id: id,
    siteId: siteId,
    certificateDate: certificateDate,
    periodYear: periodYear,
    periodMonth: periodMonth,
    periodHalf: periodHalf,
    amount: amount,
    declaredTestsTotal: declaredTestsTotal,
    notes: notes,
    status: CertificateStatus.fromDb(status),
    returnNote: returnNote,
    createdBy: createdBy,
    submittedAt: submittedAt,
    lockedAt: lockedAt,
    deletedAt: deletedAt,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}

/// Reads `certificates.amount` from a PostgREST payload as an exact decimal
/// string.
///
/// The column is `numeric(18,2)` and PostgREST serializes `numeric` as a JSON
/// number, so an uncast payload (the transition RPCs return
/// `public.certificates` as a row) arrives here as a Dart `num` and used to
/// blow up on `json['amount'] as String`. Reads of the table ask for
/// `amount:amount::text` (see `SupabaseCertificatesService.certColumns`) so the
/// exact scale survives the wire; this converter is what keeps the remaining
/// number-shaped payloads working. Money is never kept in a `double`
/// (AGENTS.md): the number is turned into text here and stays text, and every
/// total is computed in PostgreSQL.
String certificateAmountFromJson(Object? value) => switch (value) {
  final String text => text,
  final num number => number.toStringAsFixed(2),
  _ => throw FormatException('certificates.amount: unexpected ${value.runtimeType}', value),
};

/// Reads a nullable money column the same way, for a figure a site need not
/// declare at all. `certificates.declared_tests_total` is nullable, so `null`
/// passes straight through and anything else goes to
/// [certificateAmountFromJson].
String? nullableCertificateAmountFromJson(Object? value) =>
    value == null ? null : certificateAmountFromJson(value);
