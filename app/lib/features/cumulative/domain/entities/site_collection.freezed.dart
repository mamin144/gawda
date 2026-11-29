// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'site_collection.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SiteCollection {

 String get id; String get siteId; String get bucket; String get amount; DateTime get collectedOn; String? get reference; String? get notes; String? get declaredCollectedTotal;
/// Create a copy of SiteCollection
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SiteCollectionCopyWith<SiteCollection> get copyWith => _$SiteCollectionCopyWithImpl<SiteCollection>(this as SiteCollection, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SiteCollection;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SiteCollection&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.siteId, _this.siteId) || other.siteId == _this.siteId)&&(identical(other.bucket, _this.bucket) || other.bucket == _this.bucket)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.collectedOn, _this.collectedOn) || other.collectedOn == _this.collectedOn)&&(identical(other.reference, _this.reference) || other.reference == _this.reference)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.declaredCollectedTotal, _this.declaredCollectedTotal) || other.declaredCollectedTotal == _this.declaredCollectedTotal));
}


@override
int get hashCode {
  final _this = this as SiteCollection;
  return Object.hash(runtimeType,_this.id,_this.siteId,_this.bucket,_this.amount,_this.collectedOn,_this.reference,_this.notes,_this.declaredCollectedTotal);
}

@override
String toString() {
  final _this = this as SiteCollection;
  return 'SiteCollection(id: ${_this.id}, siteId: ${_this.siteId}, bucket: ${_this.bucket}, amount: ${_this.amount}, collectedOn: ${_this.collectedOn}, reference: ${_this.reference}, notes: ${_this.notes}, declaredCollectedTotal: ${_this.declaredCollectedTotal})';
}


}

/// @nodoc
abstract mixin class $SiteCollectionCopyWith<$Res>  {
  factory $SiteCollectionCopyWith(SiteCollection value, $Res Function(SiteCollection) _then) = _$SiteCollectionCopyWithImpl;
@useResult
$Res call({
 String id, String siteId, String bucket, String amount, DateTime collectedOn, String? reference, String? notes, String? declaredCollectedTotal
});




}
/// @nodoc
class _$SiteCollectionCopyWithImpl<$Res>
    implements $SiteCollectionCopyWith<$Res> {
  _$SiteCollectionCopyWithImpl(this._self, this._then);

  final SiteCollection _self;
  final $Res Function(SiteCollection) _then;

/// Create a copy of SiteCollection
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? siteId = null,Object? bucket = null,Object? amount = null,Object? collectedOn = null,Object? reference = freezed,Object? notes = freezed,Object? declaredCollectedTotal = freezed,}) {
  return _then(SiteCollection(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,bucket: null == bucket ? _self.bucket : bucket // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String,collectedOn: null == collectedOn ? _self.collectedOn : collectedOn // ignore: cast_nullable_to_non_nullable
as DateTime,reference: freezed == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,declaredCollectedTotal: freezed == declaredCollectedTotal ? _self.declaredCollectedTotal : declaredCollectedTotal // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SiteCollection].
extension SiteCollectionPatterns on SiteCollection {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SiteCollection value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SiteCollection() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SiteCollection value)  $default,){
final _that = this;
switch (_that) {
case _SiteCollection():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SiteCollection value)?  $default,){
final _that = this;
switch (_that) {
case _SiteCollection() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String siteId,  String bucket,  String amount,  DateTime collectedOn,  String? reference,  String? notes,  String? declaredCollectedTotal)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SiteCollection() when $default != null:
return $default(_that.id,_that.siteId,_that.bucket,_that.amount,_that.collectedOn,_that.reference,_that.notes,_that.declaredCollectedTotal);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String siteId,  String bucket,  String amount,  DateTime collectedOn,  String? reference,  String? notes,  String? declaredCollectedTotal)  $default,) {final _that = this;
switch (_that) {
case _SiteCollection():
return $default(_that.id,_that.siteId,_that.bucket,_that.amount,_that.collectedOn,_that.reference,_that.notes,_that.declaredCollectedTotal);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String siteId,  String bucket,  String amount,  DateTime collectedOn,  String? reference,  String? notes,  String? declaredCollectedTotal)?  $default,) {final _that = this;
switch (_that) {
case _SiteCollection() when $default != null:
return $default(_that.id,_that.siteId,_that.bucket,_that.amount,_that.collectedOn,_that.reference,_that.notes,_that.declaredCollectedTotal);case _:
  return null;

}
}

}

/// @nodoc


class _SiteCollection implements SiteCollection {
  const _SiteCollection({required this.id, required this.siteId, required this.bucket, required this.amount, required this.collectedOn, this.reference, this.notes, this.declaredCollectedTotal});
  

@override final  String id;
@override final  String siteId;
@override final  String bucket;
@override final  String amount;
@override final  DateTime collectedOn;
@override final  String? reference;
@override final  String? notes;
@override final  String? declaredCollectedTotal;

/// Create a copy of SiteCollection
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SiteCollectionCopyWith<_SiteCollection> get copyWith => __$SiteCollectionCopyWithImpl<_SiteCollection>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SiteCollection&&(identical(other.id, id) || other.id == id)&&(identical(other.siteId, siteId) || other.siteId == siteId)&&(identical(other.bucket, bucket) || other.bucket == bucket)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.collectedOn, collectedOn) || other.collectedOn == collectedOn)&&(identical(other.reference, reference) || other.reference == reference)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.declaredCollectedTotal, declaredCollectedTotal) || other.declaredCollectedTotal == declaredCollectedTotal));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,siteId,bucket,amount,collectedOn,reference,notes,declaredCollectedTotal);
}

@override
String toString() {
    return 'SiteCollection(id: $id, siteId: $siteId, bucket: $bucket, amount: $amount, collectedOn: $collectedOn, reference: $reference, notes: $notes, declaredCollectedTotal: $declaredCollectedTotal)';
}


}

/// @nodoc
abstract mixin class _$SiteCollectionCopyWith<$Res> implements $SiteCollectionCopyWith<$Res> {
  factory _$SiteCollectionCopyWith(_SiteCollection value, $Res Function(_SiteCollection) _then) = __$SiteCollectionCopyWithImpl;
@override @useResult
$Res call({
 String id, String siteId, String bucket, String amount, DateTime collectedOn, String? reference, String? notes, String? declaredCollectedTotal
});




}
/// @nodoc
class __$SiteCollectionCopyWithImpl<$Res>
    implements _$SiteCollectionCopyWith<$Res> {
  __$SiteCollectionCopyWithImpl(this._self, this._then);

  final _SiteCollection _self;
  final $Res Function(_SiteCollection) _then;

/// Create a copy of SiteCollection
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? siteId = null,Object? bucket = null,Object? amount = null,Object? collectedOn = null,Object? reference = freezed,Object? notes = freezed,Object? declaredCollectedTotal = freezed,}) {
  return _then(_SiteCollection(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,bucket: null == bucket ? _self.bucket : bucket // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String,collectedOn: null == collectedOn ? _self.collectedOn : collectedOn // ignore: cast_nullable_to_non_nullable
as DateTime,reference: freezed == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,declaredCollectedTotal: freezed == declaredCollectedTotal ? _self.declaredCollectedTotal : declaredCollectedTotal // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
