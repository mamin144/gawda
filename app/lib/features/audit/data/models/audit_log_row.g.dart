// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audit_log_row.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AuditActorRow _$AuditActorRowFromJson(Map<String, dynamic> json) =>
    _AuditActorRow(fullName: json['full_name'] as String?);

Map<String, dynamic> _$AuditActorRowToJson(_AuditActorRow instance) =>
    <String, dynamic>{'full_name': instance.fullName};

_AuditLogRow _$AuditLogRowFromJson(Map<String, dynamic> json) => _AuditLogRow(
  id: (json['id'] as num).toInt(),
  actorId: json['actor_id'] as String?,
  action: json['action'] as String,
  entity: json['entity'] as String,
  entityId: json['entity_id'] as String?,
  before: json['before'] as Map<String, dynamic>?,
  after: json['after'] as Map<String, dynamic>?,
  reason: json['reason'] as String?,
  createdAt: DateTime.parse(json['created_at'] as String),
  actor: json['actor'] == null
      ? null
      : AuditActorRow.fromJson(json['actor'] as Map<String, dynamic>),
);

Map<String, dynamic> _$AuditLogRowToJson(_AuditLogRow instance) =>
    <String, dynamic>{
      'id': instance.id,
      'actor_id': instance.actorId,
      'action': instance.action,
      'entity': instance.entity,
      'entity_id': instance.entityId,
      'before': instance.before,
      'after': instance.after,
      'reason': instance.reason,
      'created_at': instance.createdAt.toIso8601String(),
      'actor': instance.actor,
    };
