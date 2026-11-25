// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'collection_bucket.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CollectionBucket {

 String get code; String get labelAr; bool get countsAsCollected; int get sortOrder;
/// Create a copy of CollectionBucket
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CollectionBucketCopyWith<CollectionBucket> get copyWith => _$CollectionBucketCopyWithImpl<CollectionBucket>(this as CollectionBucket, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CollectionBucket;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CollectionBucket&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.labelAr, _this.labelAr) || other.labelAr == _this.labelAr)&&(identical(other.countsAsCollected, _this.countsAsCollected) || other.countsAsCollected == _this.countsAsCollected)&&(identical(other.sortOrder, _this.sortOrder) || other.sortOrder == _this.sortOrder));
}


@override
int get hashCode {
  final _this = this as CollectionBucket;
  return Object.hash(runtimeType,_this.code,_this.labelAr,_this.countsAsCollected,_this.sortOrder);
}

@override
String toString() {
  final _this = this as CollectionBucket;
  return 'CollectionBucket(code: ${_this.code}, labelAr: ${_this.labelAr}, countsAsCollected: ${_this.countsAsCollected}, sortOrder: ${_this.sortOrder})';
}


}

/// @nodoc
abstract mixin class $CollectionBucketCopyWith<$Res>  {
  factory $CollectionBucketCopyWith(CollectionBucket value, $Res Function(CollectionBucket) _then) = _$CollectionBucketCopyWithImpl;
@useResult
$Res call({
 String code, String labelAr, bool countsAsCollected, int sortOrder
});




}
/// @nodoc
class _$CollectionBucketCopyWithImpl<$Res>
    implements $CollectionBucketCopyWith<$Res> {
  _$CollectionBucketCopyWithImpl(this._self, this._then);

  final CollectionBucket _self;
  final $Res Function(CollectionBucket) _then;

/// Create a copy of CollectionBucket
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? labelAr = null,Object? countsAsCollected = null,Object? sortOrder = null,}) {
  return _then(CollectionBucket(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,labelAr: null == labelAr ? _self.labelAr : labelAr // ignore: cast_nullable_to_non_nullable
as String,countsAsCollected: null == countsAsCollected ? _self.countsAsCollected : countsAsCollected // ignore: cast_nullable_to_non_nullable
as bool,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [CollectionBucket].
extension CollectionBucketPatterns on CollectionBucket {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CollectionBucket value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CollectionBucket() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CollectionBucket value)  $default,){
final _that = this;
switch (_that) {
case _CollectionBucket():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CollectionBucket value)?  $default,){
final _that = this;
switch (_that) {
case _CollectionBucket() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  String labelAr,  bool countsAsCollected,  int sortOrder)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CollectionBucket() when $default != null:
return $default(_that.code,_that.labelAr,_that.countsAsCollected,_that.sortOrder);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  String labelAr,  bool countsAsCollected,  int sortOrder)  $default,) {final _that = this;
switch (_that) {
case _CollectionBucket():
return $default(_that.code,_that.labelAr,_that.countsAsCollected,_that.sortOrder);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  String labelAr,  bool countsAsCollected,  int sortOrder)?  $default,) {final _that = this;
switch (_that) {
case _CollectionBucket() when $default != null:
return $default(_that.code,_that.labelAr,_that.countsAsCollected,_that.sortOrder);case _:
  return null;

}
}

}

/// @nodoc


class _CollectionBucket implements CollectionBucket {
  const _CollectionBucket({required this.code, required this.labelAr, required this.countsAsCollected, required this.sortOrder});
  

@override final  String code;
@override final  String labelAr;
@override final  bool countsAsCollected;
@override final  int sortOrder;

/// Create a copy of CollectionBucket
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CollectionBucketCopyWith<_CollectionBucket> get copyWith => __$CollectionBucketCopyWithImpl<_CollectionBucket>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CollectionBucket&&(identical(other.code, code) || other.code == code)&&(identical(other.labelAr, labelAr) || other.labelAr == labelAr)&&(identical(other.countsAsCollected, countsAsCollected) || other.countsAsCollected == countsAsCollected)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,labelAr,countsAsCollected,sortOrder);
}

@override
String toString() {
    return 'CollectionBucket(code: $code, labelAr: $labelAr, countsAsCollected: $countsAsCollected, sortOrder: $sortOrder)';
}


}

/// @nodoc
abstract mixin class _$CollectionBucketCopyWith<$Res> implements $CollectionBucketCopyWith<$Res> {
  factory _$CollectionBucketCopyWith(_CollectionBucket value, $Res Function(_CollectionBucket) _then) = __$CollectionBucketCopyWithImpl;
@override @useResult
$Res call({
 String code, String labelAr, bool countsAsCollected, int sortOrder
});




}
/// @nodoc
class __$CollectionBucketCopyWithImpl<$Res>
    implements _$CollectionBucketCopyWith<$Res> {
  __$CollectionBucketCopyWithImpl(this._self, this._then);

  final _CollectionBucket _self;
  final $Res Function(_CollectionBucket) _then;

/// Create a copy of CollectionBucket
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? labelAr = null,Object? countsAsCollected = null,Object? sortOrder = null,}) {
  return _then(_CollectionBucket(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,labelAr: null == labelAr ? _self.labelAr : labelAr // ignore: cast_nullable_to_non_nullable
as String,countsAsCollected: null == countsAsCollected ? _self.countsAsCollected : countsAsCollected // ignore: cast_nullable_to_non_nullable
as bool,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$CollectionBucketTotal {

 String get bucket; String get labelAr; bool get countsAsCollected; int get receiptCount; String get bucketTotal;
/// Create a copy of CollectionBucketTotal
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CollectionBucketTotalCopyWith<CollectionBucketTotal> get copyWith => _$CollectionBucketTotalCopyWithImpl<CollectionBucketTotal>(this as CollectionBucketTotal, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CollectionBucketTotal;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CollectionBucketTotal&&(identical(other.bucket, _this.bucket) || other.bucket == _this.bucket)&&(identical(other.labelAr, _this.labelAr) || other.labelAr == _this.labelAr)&&(identical(other.countsAsCollected, _this.countsAsCollected) || other.countsAsCollected == _this.countsAsCollected)&&(identical(other.receiptCount, _this.receiptCount) || other.receiptCount == _this.receiptCount)&&(identical(other.bucketTotal, _this.bucketTotal) || other.bucketTotal == _this.bucketTotal));
}


@override
int get hashCode {
  final _this = this as CollectionBucketTotal;
  return Object.hash(runtimeType,_this.bucket,_this.labelAr,_this.countsAsCollected,_this.receiptCount,_this.bucketTotal);
}

@override
String toString() {
  final _this = this as CollectionBucketTotal;
  return 'CollectionBucketTotal(bucket: ${_this.bucket}, labelAr: ${_this.labelAr}, countsAsCollected: ${_this.countsAsCollected}, receiptCount: ${_this.receiptCount}, bucketTotal: ${_this.bucketTotal})';
}


}

/// @nodoc
abstract mixin class $CollectionBucketTotalCopyWith<$Res>  {
  factory $CollectionBucketTotalCopyWith(CollectionBucketTotal value, $Res Function(CollectionBucketTotal) _then) = _$CollectionBucketTotalCopyWithImpl;
@useResult
$Res call({
 String bucket, String labelAr, bool countsAsCollected, int receiptCount, String bucketTotal
});




}
/// @nodoc
class _$CollectionBucketTotalCopyWithImpl<$Res>
    implements $CollectionBucketTotalCopyWith<$Res> {
  _$CollectionBucketTotalCopyWithImpl(this._self, this._then);

  final CollectionBucketTotal _self;
  final $Res Function(CollectionBucketTotal) _then;

/// Create a copy of CollectionBucketTotal
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bucket = null,Object? labelAr = null,Object? countsAsCollected = null,Object? receiptCount = null,Object? bucketTotal = null,}) {
  return _then(CollectionBucketTotal(
bucket: null == bucket ? _self.bucket : bucket // ignore: cast_nullable_to_non_nullable
as String,labelAr: null == labelAr ? _self.labelAr : labelAr // ignore: cast_nullable_to_non_nullable
as String,countsAsCollected: null == countsAsCollected ? _self.countsAsCollected : countsAsCollected // ignore: cast_nullable_to_non_nullable
as bool,receiptCount: null == receiptCount ? _self.receiptCount : receiptCount // ignore: cast_nullable_to_non_nullable
as int,bucketTotal: null == bucketTotal ? _self.bucketTotal : bucketTotal // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CollectionBucketTotal].
extension CollectionBucketTotalPatterns on CollectionBucketTotal {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CollectionBucketTotal value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CollectionBucketTotal() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CollectionBucketTotal value)  $default,){
final _that = this;
switch (_that) {
case _CollectionBucketTotal():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CollectionBucketTotal value)?  $default,){
final _that = this;
switch (_that) {
case _CollectionBucketTotal() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String bucket,  String labelAr,  bool countsAsCollected,  int receiptCount,  String bucketTotal)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CollectionBucketTotal() when $default != null:
return $default(_that.bucket,_that.labelAr,_that.countsAsCollected,_that.receiptCount,_that.bucketTotal);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String bucket,  String labelAr,  bool countsAsCollected,  int receiptCount,  String bucketTotal)  $default,) {final _that = this;
switch (_that) {
case _CollectionBucketTotal():
return $default(_that.bucket,_that.labelAr,_that.countsAsCollected,_that.receiptCount,_that.bucketTotal);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String bucket,  String labelAr,  bool countsAsCollected,  int receiptCount,  String bucketTotal)?  $default,) {final _that = this;
switch (_that) {
case _CollectionBucketTotal() when $default != null:
return $default(_that.bucket,_that.labelAr,_that.countsAsCollected,_that.receiptCount,_that.bucketTotal);case _:
  return null;

}
}

}

/// @nodoc


class _CollectionBucketTotal implements CollectionBucketTotal {
  const _CollectionBucketTotal({required this.bucket, required this.labelAr, required this.countsAsCollected, required this.receiptCount, required this.bucketTotal});
  

@override final  String bucket;
@override final  String labelAr;
@override final  bool countsAsCollected;
@override final  int receiptCount;
@override final  String bucketTotal;

/// Create a copy of CollectionBucketTotal
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CollectionBucketTotalCopyWith<_CollectionBucketTotal> get copyWith => __$CollectionBucketTotalCopyWithImpl<_CollectionBucketTotal>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CollectionBucketTotal&&(identical(other.bucket, bucket) || other.bucket == bucket)&&(identical(other.labelAr, labelAr) || other.labelAr == labelAr)&&(identical(other.countsAsCollected, countsAsCollected) || other.countsAsCollected == countsAsCollected)&&(identical(other.receiptCount, receiptCount) || other.receiptCount == receiptCount)&&(identical(other.bucketTotal, bucketTotal) || other.bucketTotal == bucketTotal));
}


@override
int get hashCode {
    return Object.hash(runtimeType,bucket,labelAr,countsAsCollected,receiptCount,bucketTotal);
}

@override
String toString() {
    return 'CollectionBucketTotal(bucket: $bucket, labelAr: $labelAr, countsAsCollected: $countsAsCollected, receiptCount: $receiptCount, bucketTotal: $bucketTotal)';
}


}

/// @nodoc
abstract mixin class _$CollectionBucketTotalCopyWith<$Res> implements $CollectionBucketTotalCopyWith<$Res> {
  factory _$CollectionBucketTotalCopyWith(_CollectionBucketTotal value, $Res Function(_CollectionBucketTotal) _then) = __$CollectionBucketTotalCopyWithImpl;
@override @useResult
$Res call({
 String bucket, String labelAr, bool countsAsCollected, int receiptCount, String bucketTotal
});




}
/// @nodoc
class __$CollectionBucketTotalCopyWithImpl<$Res>
    implements _$CollectionBucketTotalCopyWith<$Res> {
  __$CollectionBucketTotalCopyWithImpl(this._self, this._then);

  final _CollectionBucketTotal _self;
  final $Res Function(_CollectionBucketTotal) _then;

/// Create a copy of CollectionBucketTotal
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bucket = null,Object? labelAr = null,Object? countsAsCollected = null,Object? receiptCount = null,Object? bucketTotal = null,}) {
  return _then(_CollectionBucketTotal(
bucket: null == bucket ? _self.bucket : bucket // ignore: cast_nullable_to_non_nullable
as String,labelAr: null == labelAr ? _self.labelAr : labelAr // ignore: cast_nullable_to_non_nullable
as String,countsAsCollected: null == countsAsCollected ? _self.countsAsCollected : countsAsCollected // ignore: cast_nullable_to_non_nullable
as bool,receiptCount: null == receiptCount ? _self.receiptCount : receiptCount // ignore: cast_nullable_to_non_nullable
as int,bucketTotal: null == bucketTotal ? _self.bucketTotal : bucketTotal // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
