import 'package:freezed_annotation/freezed_annotation.dart';

part 'audit_entry.freezed.dart';

/// One row of the append-only `audit_logs` table, as the viewer shows it.
///
/// [before] and [after] are the raw jsonb snapshots; [actorName] comes from the
/// embedded `profiles.full_name`. [entityId] is nullable because the row model
/// tolerates a missing column even though the table declares it `not null`.
@freezed
abstract class AuditEntry with _$AuditEntry {
  const factory AuditEntry({
    required int id,
    required String action,
    required String entity,
    String? entityId,
    String? actorId,
    String? actorName,
    String? reason,
    required DateTime createdAt,
    Map<String, dynamic>? before,
    Map<String, dynamic>? after,
  }) = _AuditEntry;
}
