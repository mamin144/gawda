import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/audit_entry.dart';

part 'audit_log_row.freezed.dart';
part 'audit_log_row.g.dart';

/// The embedded `actor:profiles(full_name)` relation of an audit row.
@freezed
abstract class AuditActorRow with _$AuditActorRow {
  const factory AuditActorRow({
    @JsonKey(name: 'full_name') String? fullName,
  }) = _AuditActorRow;

  factory AuditActorRow.fromJson(Map<String, dynamic> json) => _$AuditActorRowFromJson(json);
}

/// Raw `public.audit_logs` row joined with the actor's profile name.
@freezed
abstract class AuditLogRow with _$AuditLogRow {
  const factory AuditLogRow({
    required int id,
    @JsonKey(name: 'actor_id') String? actorId,
    required String action,
    required String entity,
    @JsonKey(name: 'entity_id') String? entityId,
    Map<String, dynamic>? before,
    Map<String, dynamic>? after,
    String? reason,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    AuditActorRow? actor,
  }) = _AuditLogRow;

  factory AuditLogRow.fromJson(Map<String, dynamic> json) => _$AuditLogRowFromJson(json);
}

extension AuditLogRowMapping on AuditLogRow {
  AuditEntry toDomain() => AuditEntry(
    id: id,
    action: action,
    entity: entity,
    entityId: entityId,
    actorId: actorId,
    actorName: actor?.fullName,
    reason: reason,
    createdAt: createdAt,
    before: before,
    after: after,
  );
}
