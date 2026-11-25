// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'audit_log_row.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AuditActorRow {

@JsonKey(name: 'full_name') String? get fullName;
/// Create a copy of AuditActorRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuditActorRowCopyWith<AuditActorRow> get copyWith => _$AuditActorRowCopyWithImpl<AuditActorRow>(this as AuditActorRow, _$identity);

  /// Serializes this AuditActorRow to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AuditActorRow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuditActorRow&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AuditActorRow;
  return Object.hash(runtimeType,_this.fullName);
}

@override
String toString() {
  final _this = this as AuditActorRow;
  return 'AuditActorRow(fullName: ${_this.fullName})';
}


}

/// @nodoc
abstract mixin class $AuditActorRowCopyWith<$Res>  {
  factory $AuditActorRowCopyWith(AuditActorRow value, $Res Function(AuditActorRow) _then) = _$AuditActorRowCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'full_name') String? fullName
});




}
/// @nodoc
class _$AuditActorRowCopyWithImpl<$Res>
    implements $AuditActorRowCopyWith<$Res> {
  _$AuditActorRowCopyWithImpl(this._self, this._then);

  final AuditActorRow _self;
  final $Res Function(AuditActorRow) _then;

/// Create a copy of AuditActorRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fullName = freezed,}) {
  return _then(AuditActorRow(
fullName: freezed == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AuditActorRow].
extension AuditActorRowPatterns on AuditActorRow {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuditActorRow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuditActorRow() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuditActorRow value)  $default,){
final _that = this;
switch (_that) {
case _AuditActorRow():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuditActorRow value)?  $default,){
final _that = this;
switch (_that) {
case _AuditActorRow() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'full_name')  String? fullName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuditActorRow() when $default != null:
return $default(_that.fullName);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'full_name')  String? fullName)  $default,) {final _that = this;
switch (_that) {
case _AuditActorRow():
return $default(_that.fullName);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'full_name')  String? fullName)?  $default,) {final _that = this;
switch (_that) {
case _AuditActorRow() when $default != null:
return $default(_that.fullName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AuditActorRow implements AuditActorRow {
  const _AuditActorRow({@JsonKey(name: 'full_name') this.fullName});
  factory _AuditActorRow.fromJson(Map<String, dynamic> json) => _$AuditActorRowFromJson(json);

@override@JsonKey(name: 'full_name') final  String? fullName;

/// Create a copy of AuditActorRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuditActorRowCopyWith<_AuditActorRow> get copyWith => __$AuditActorRowCopyWithImpl<_AuditActorRow>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AuditActorRowToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuditActorRow&&(identical(other.fullName, fullName) || other.fullName == fullName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,fullName);
}

@override
String toString() {
    return 'AuditActorRow(fullName: $fullName)';
}


}

/// @nodoc
abstract mixin class _$AuditActorRowCopyWith<$Res> implements $AuditActorRowCopyWith<$Res> {
  factory _$AuditActorRowCopyWith(_AuditActorRow value, $Res Function(_AuditActorRow) _then) = __$AuditActorRowCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'full_name') String? fullName
});




}
/// @nodoc
class __$AuditActorRowCopyWithImpl<$Res>
    implements _$AuditActorRowCopyWith<$Res> {
  __$AuditActorRowCopyWithImpl(this._self, this._then);

  final _AuditActorRow _self;
  final $Res Function(_AuditActorRow) _then;

/// Create a copy of AuditActorRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fullName = freezed,}) {
  return _then(_AuditActorRow(
fullName: freezed == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$AuditLogRow {

 int get id;@JsonKey(name: 'actor_id') String? get actorId; String get action; String get entity;@JsonKey(name: 'entity_id') String? get entityId; Map<String, dynamic>? get before; Map<String, dynamic>? get after; String? get reason;@JsonKey(name: 'created_at') DateTime get createdAt; AuditActorRow? get actor;
/// Create a copy of AuditLogRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuditLogRowCopyWith<AuditLogRow> get copyWith => _$AuditLogRowCopyWithImpl<AuditLogRow>(this as AuditLogRow, _$identity);

  /// Serializes this AuditLogRow to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AuditLogRow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuditLogRow&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.actorId, _this.actorId) || other.actorId == _this.actorId)&&(identical(other.action, _this.action) || other.action == _this.action)&&(identical(other.entity, _this.entity) || other.entity == _this.entity)&&(identical(other.entityId, _this.entityId) || other.entityId == _this.entityId)&&const DeepCollectionEquality().equals(other.before, _this.before)&&const DeepCollectionEquality().equals(other.after, _this.after)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.actor, _this.actor) || other.actor == _this.actor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AuditLogRow;
  return Object.hash(runtimeType,_this.id,_this.actorId,_this.action,_this.entity,_this.entityId,const DeepCollectionEquality().hash(_this.before),const DeepCollectionEquality().hash(_this.after),_this.reason,_this.createdAt,_this.actor);
}

@override
String toString() {
  final _this = this as AuditLogRow;
  return 'AuditLogRow(id: ${_this.id}, actorId: ${_this.actorId}, action: ${_this.action}, entity: ${_this.entity}, entityId: ${_this.entityId}, before: ${_this.before}, after: ${_this.after}, reason: ${_this.reason}, createdAt: ${_this.createdAt}, actor: ${_this.actor})';
}


}

/// @nodoc
abstract mixin class $AuditLogRowCopyWith<$Res>  {
  factory $AuditLogRowCopyWith(AuditLogRow value, $Res Function(AuditLogRow) _then) = _$AuditLogRowCopyWithImpl;
@useResult
$Res call({
 int id,@JsonKey(name: 'actor_id') String? actorId, String action, String entity,@JsonKey(name: 'entity_id') String? entityId, Map<String, dynamic>? before, Map<String, dynamic>? after, String? reason,@JsonKey(name: 'created_at') DateTime createdAt, AuditActorRow? actor
});


$AuditActorRowCopyWith<$Res>? get actor;

}
/// @nodoc
class _$AuditLogRowCopyWithImpl<$Res>
    implements $AuditLogRowCopyWith<$Res> {
  _$AuditLogRowCopyWithImpl(this._self, this._then);

  final AuditLogRow _self;
  final $Res Function(AuditLogRow) _then;

/// Create a copy of AuditLogRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? actorId = freezed,Object? action = null,Object? entity = null,Object? entityId = freezed,Object? before = freezed,Object? after = freezed,Object? reason = freezed,Object? createdAt = null,Object? actor = freezed,}) {
  return _then(AuditLogRow(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,actorId: freezed == actorId ? _self.actorId : actorId // ignore: cast_nullable_to_non_nullable
as String?,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,entity: null == entity ? _self.entity : entity // ignore: cast_nullable_to_non_nullable
as String,entityId: freezed == entityId ? _self.entityId : entityId // ignore: cast_nullable_to_non_nullable
as String?,before: freezed == before ? _self.before : before // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,after: freezed == after ? _self.after : after // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,actor: freezed == actor ? _self.actor : actor // ignore: cast_nullable_to_non_nullable
as AuditActorRow?,
  ));
}
/// Create a copy of AuditLogRow
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuditActorRowCopyWith<$Res>? get actor {
    if (_self.actor == null) {
    return null;
  }

  return $AuditActorRowCopyWith<$Res>(_self.actor!, (value) {
    return _then(_self.copyWith(actor: value));
  });
}
}


/// Adds pattern-matching-related methods to [AuditLogRow].
extension AuditLogRowPatterns on AuditLogRow {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuditLogRow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuditLogRow() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuditLogRow value)  $default,){
final _that = this;
switch (_that) {
case _AuditLogRow():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuditLogRow value)?  $default,){
final _that = this;
switch (_that) {
case _AuditLogRow() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'actor_id')  String? actorId,  String action,  String entity, @JsonKey(name: 'entity_id')  String? entityId,  Map<String, dynamic>? before,  Map<String, dynamic>? after,  String? reason, @JsonKey(name: 'created_at')  DateTime createdAt,  AuditActorRow? actor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuditLogRow() when $default != null:
return $default(_that.id,_that.actorId,_that.action,_that.entity,_that.entityId,_that.before,_that.after,_that.reason,_that.createdAt,_that.actor);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'actor_id')  String? actorId,  String action,  String entity, @JsonKey(name: 'entity_id')  String? entityId,  Map<String, dynamic>? before,  Map<String, dynamic>? after,  String? reason, @JsonKey(name: 'created_at')  DateTime createdAt,  AuditActorRow? actor)  $default,) {final _that = this;
switch (_that) {
case _AuditLogRow():
return $default(_that.id,_that.actorId,_that.action,_that.entity,_that.entityId,_that.before,_that.after,_that.reason,_that.createdAt,_that.actor);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id, @JsonKey(name: 'actor_id')  String? actorId,  String action,  String entity, @JsonKey(name: 'entity_id')  String? entityId,  Map<String, dynamic>? before,  Map<String, dynamic>? after,  String? reason, @JsonKey(name: 'created_at')  DateTime createdAt,  AuditActorRow? actor)?  $default,) {final _that = this;
switch (_that) {
case _AuditLogRow() when $default != null:
return $default(_that.id,_that.actorId,_that.action,_that.entity,_that.entityId,_that.before,_that.after,_that.reason,_that.createdAt,_that.actor);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AuditLogRow implements AuditLogRow {
  const _AuditLogRow({required this.id, @JsonKey(name: 'actor_id') this.actorId, required this.action, required this.entity, @JsonKey(name: 'entity_id') this.entityId,  Map<String, dynamic>? before,  Map<String, dynamic>? after, this.reason, @JsonKey(name: 'created_at') required this.createdAt, this.actor}): _before = before,_after = after;
  factory _AuditLogRow.fromJson(Map<String, dynamic> json) => _$AuditLogRowFromJson(json);

@override final  int id;
@override@JsonKey(name: 'actor_id') final  String? actorId;
@override final  String action;
@override final  String entity;
@override@JsonKey(name: 'entity_id') final  String? entityId;
 final  Map<String, dynamic>? _before;
@override Map<String, dynamic>? get before {
  final value = _before;
  if (value == null) return null;
  if (_before is EqualUnmodifiableMapView) return _before;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

 final  Map<String, dynamic>? _after;
@override Map<String, dynamic>? get after {
  final value = _after;
  if (value == null) return null;
  if (_after is EqualUnmodifiableMapView) return _after;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

@override final  String? reason;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
@override final  AuditActorRow? actor;

/// Create a copy of AuditLogRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuditLogRowCopyWith<_AuditLogRow> get copyWith => __$AuditLogRowCopyWithImpl<_AuditLogRow>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AuditLogRowToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuditLogRow&&(identical(other.id, id) || other.id == id)&&(identical(other.actorId, actorId) || other.actorId == actorId)&&(identical(other.action, action) || other.action == action)&&(identical(other.entity, entity) || other.entity == entity)&&(identical(other.entityId, entityId) || other.entityId == entityId)&&const DeepCollectionEquality().equals(other.before, _before)&&const DeepCollectionEquality().equals(other.after, _after)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.actor, actor) || other.actor == actor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,actorId,action,entity,entityId,const DeepCollectionEquality().hash(_before),const DeepCollectionEquality().hash(_after),reason,createdAt,actor);
}

@override
String toString() {
    return 'AuditLogRow(id: $id, actorId: $actorId, action: $action, entity: $entity, entityId: $entityId, before: $before, after: $after, reason: $reason, createdAt: $createdAt, actor: $actor)';
}


}

/// @nodoc
abstract mixin class _$AuditLogRowCopyWith<$Res> implements $AuditLogRowCopyWith<$Res> {
  factory _$AuditLogRowCopyWith(_AuditLogRow value, $Res Function(_AuditLogRow) _then) = __$AuditLogRowCopyWithImpl;
@override @useResult
$Res call({
 int id,@JsonKey(name: 'actor_id') String? actorId, String action, String entity,@JsonKey(name: 'entity_id') String? entityId, Map<String, dynamic>? before, Map<String, dynamic>? after, String? reason,@JsonKey(name: 'created_at') DateTime createdAt, AuditActorRow? actor
});


@override $AuditActorRowCopyWith<$Res>? get actor;

}
/// @nodoc
class __$AuditLogRowCopyWithImpl<$Res>
    implements _$AuditLogRowCopyWith<$Res> {
  __$AuditLogRowCopyWithImpl(this._self, this._then);

  final _AuditLogRow _self;
  final $Res Function(_AuditLogRow) _then;

/// Create a copy of AuditLogRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? actorId = freezed,Object? action = null,Object? entity = null,Object? entityId = freezed,Object? before = freezed,Object? after = freezed,Object? reason = freezed,Object? createdAt = null,Object? actor = freezed,}) {
  return _then(_AuditLogRow(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,actorId: freezed == actorId ? _self.actorId : actorId // ignore: cast_nullable_to_non_nullable
as String?,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,entity: null == entity ? _self.entity : entity // ignore: cast_nullable_to_non_nullable
as String,entityId: freezed == entityId ? _self.entityId : entityId // ignore: cast_nullable_to_non_nullable
as String?,before: freezed == before ? _self._before : before // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,after: freezed == after ? _self._after : after // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,actor: freezed == actor ? _self.actor : actor // ignore: cast_nullable_to_non_nullable
as AuditActorRow?,
  ));
}

/// Create a copy of AuditLogRow
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuditActorRowCopyWith<$Res>? get actor {
    if (_self.actor == null) {
    return null;
  }

  return $AuditActorRowCopyWith<$Res>(_self.actor!, (value) {
    return _then(_self.copyWith(actor: value));
  });
}
}

// dart format on
