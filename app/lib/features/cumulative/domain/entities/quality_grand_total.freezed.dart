// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'quality_grand_total.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$QualityGrandTotal {

 int get siteCount; String get testsTotal; String get collectedTotal; String get remaining; String get testsPending;/// [testsTotal] plus [testsPending], summed by the database.
 String get testsTotalInclusive;/// [testsTotalInclusive] minus [collectedTotal], signed, never clamped.
 String get remainingInclusive;
/// Create a copy of QualityGrandTotal
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QualityGrandTotalCopyWith<QualityGrandTotal> get copyWith => _$QualityGrandTotalCopyWithImpl<QualityGrandTotal>(this as QualityGrandTotal, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as QualityGrandTotal;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QualityGrandTotal&&(identical(other.siteCount, _this.siteCount) || other.siteCount == _this.siteCount)&&(identical(other.testsTotal, _this.testsTotal) || other.testsTotal == _this.testsTotal)&&(identical(other.collectedTotal, _this.collectedTotal) || other.collectedTotal == _this.collectedTotal)&&(identical(other.remaining, _this.remaining) || other.remaining == _this.remaining)&&(identical(other.testsPending, _this.testsPending) || other.testsPending == _this.testsPending)&&(identical(other.testsTotalInclusive, _this.testsTotalInclusive) || other.testsTotalInclusive == _this.testsTotalInclusive)&&(identical(other.remainingInclusive, _this.remainingInclusive) || other.remainingInclusive == _this.remainingInclusive));
}


@override
int get hashCode {
  final _this = this as QualityGrandTotal;
  return Object.hash(runtimeType,_this.siteCount,_this.testsTotal,_this.collectedTotal,_this.remaining,_this.testsPending,_this.testsTotalInclusive,_this.remainingInclusive);
}

@override
String toString() {
  final _this = this as QualityGrandTotal;
  return 'QualityGrandTotal(siteCount: ${_this.siteCount}, testsTotal: ${_this.testsTotal}, collectedTotal: ${_this.collectedTotal}, remaining: ${_this.remaining}, testsPending: ${_this.testsPending}, testsTotalInclusive: ${_this.testsTotalInclusive}, remainingInclusive: ${_this.remainingInclusive})';
}


}

/// @nodoc
abstract mixin class $QualityGrandTotalCopyWith<$Res>  {
  factory $QualityGrandTotalCopyWith(QualityGrandTotal value, $Res Function(QualityGrandTotal) _then) = _$QualityGrandTotalCopyWithImpl;
@useResult
$Res call({
 int siteCount, String testsTotal, String collectedTotal, String remaining, String testsPending, String testsTotalInclusive, String remainingInclusive
});




}
/// @nodoc
class _$QualityGrandTotalCopyWithImpl<$Res>
    implements $QualityGrandTotalCopyWith<$Res> {
  _$QualityGrandTotalCopyWithImpl(this._self, this._then);

  final QualityGrandTotal _self;
  final $Res Function(QualityGrandTotal) _then;

/// Create a copy of QualityGrandTotal
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? siteCount = null,Object? testsTotal = null,Object? collectedTotal = null,Object? remaining = null,Object? testsPending = null,Object? testsTotalInclusive = null,Object? remainingInclusive = null,}) {
  return _then(QualityGrandTotal(
siteCount: null == siteCount ? _self.siteCount : siteCount // ignore: cast_nullable_to_non_nullable
as int,testsTotal: null == testsTotal ? _self.testsTotal : testsTotal // ignore: cast_nullable_to_non_nullable
as String,collectedTotal: null == collectedTotal ? _self.collectedTotal : collectedTotal // ignore: cast_nullable_to_non_nullable
as String,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as String,testsPending: null == testsPending ? _self.testsPending : testsPending // ignore: cast_nullable_to_non_nullable
as String,testsTotalInclusive: null == testsTotalInclusive ? _self.testsTotalInclusive : testsTotalInclusive // ignore: cast_nullable_to_non_nullable
as String,remainingInclusive: null == remainingInclusive ? _self.remainingInclusive : remainingInclusive // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [QualityGrandTotal].
extension QualityGrandTotalPatterns on QualityGrandTotal {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QualityGrandTotal value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QualityGrandTotal() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QualityGrandTotal value)  $default,){
final _that = this;
switch (_that) {
case _QualityGrandTotal():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QualityGrandTotal value)?  $default,){
final _that = this;
switch (_that) {
case _QualityGrandTotal() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int siteCount,  String testsTotal,  String collectedTotal,  String remaining,  String testsPending,  String testsTotalInclusive,  String remainingInclusive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QualityGrandTotal() when $default != null:
return $default(_that.siteCount,_that.testsTotal,_that.collectedTotal,_that.remaining,_that.testsPending,_that.testsTotalInclusive,_that.remainingInclusive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int siteCount,  String testsTotal,  String collectedTotal,  String remaining,  String testsPending,  String testsTotalInclusive,  String remainingInclusive)  $default,) {final _that = this;
switch (_that) {
case _QualityGrandTotal():
return $default(_that.siteCount,_that.testsTotal,_that.collectedTotal,_that.remaining,_that.testsPending,_that.testsTotalInclusive,_that.remainingInclusive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int siteCount,  String testsTotal,  String collectedTotal,  String remaining,  String testsPending,  String testsTotalInclusive,  String remainingInclusive)?  $default,) {final _that = this;
switch (_that) {
case _QualityGrandTotal() when $default != null:
return $default(_that.siteCount,_that.testsTotal,_that.collectedTotal,_that.remaining,_that.testsPending,_that.testsTotalInclusive,_that.remainingInclusive);case _:
  return null;

}
}

}

/// @nodoc


class _QualityGrandTotal extends QualityGrandTotal {
  const _QualityGrandTotal({required this.siteCount, required this.testsTotal, required this.collectedTotal, required this.remaining, required this.testsPending, required this.testsTotalInclusive, required this.remainingInclusive}): super._();
  

@override final  int siteCount;
@override final  String testsTotal;
@override final  String collectedTotal;
@override final  String remaining;
@override final  String testsPending;
/// [testsTotal] plus [testsPending], summed by the database.
@override final  String testsTotalInclusive;
/// [testsTotalInclusive] minus [collectedTotal], signed, never clamped.
@override final  String remainingInclusive;

/// Create a copy of QualityGrandTotal
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QualityGrandTotalCopyWith<_QualityGrandTotal> get copyWith => __$QualityGrandTotalCopyWithImpl<_QualityGrandTotal>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _QualityGrandTotal&&(identical(other.siteCount, siteCount) || other.siteCount == siteCount)&&(identical(other.testsTotal, testsTotal) || other.testsTotal == testsTotal)&&(identical(other.collectedTotal, collectedTotal) || other.collectedTotal == collectedTotal)&&(identical(other.remaining, remaining) || other.remaining == remaining)&&(identical(other.testsPending, testsPending) || other.testsPending == testsPending)&&(identical(other.testsTotalInclusive, testsTotalInclusive) || other.testsTotalInclusive == testsTotalInclusive)&&(identical(other.remainingInclusive, remainingInclusive) || other.remainingInclusive == remainingInclusive));
}


@override
int get hashCode {
    return Object.hash(runtimeType,siteCount,testsTotal,collectedTotal,remaining,testsPending,testsTotalInclusive,remainingInclusive);
}

@override
String toString() {
    return 'QualityGrandTotal(siteCount: $siteCount, testsTotal: $testsTotal, collectedTotal: $collectedTotal, remaining: $remaining, testsPending: $testsPending, testsTotalInclusive: $testsTotalInclusive, remainingInclusive: $remainingInclusive)';
}


}

/// @nodoc
abstract mixin class _$QualityGrandTotalCopyWith<$Res> implements $QualityGrandTotalCopyWith<$Res> {
  factory _$QualityGrandTotalCopyWith(_QualityGrandTotal value, $Res Function(_QualityGrandTotal) _then) = __$QualityGrandTotalCopyWithImpl;
@override @useResult
$Res call({
 int siteCount, String testsTotal, String collectedTotal, String remaining, String testsPending, String testsTotalInclusive, String remainingInclusive
});




}
/// @nodoc
class __$QualityGrandTotalCopyWithImpl<$Res>
    implements _$QualityGrandTotalCopyWith<$Res> {
  __$QualityGrandTotalCopyWithImpl(this._self, this._then);

  final _QualityGrandTotal _self;
  final $Res Function(_QualityGrandTotal) _then;

/// Create a copy of QualityGrandTotal
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? siteCount = null,Object? testsTotal = null,Object? collectedTotal = null,Object? remaining = null,Object? testsPending = null,Object? testsTotalInclusive = null,Object? remainingInclusive = null,}) {
  return _then(_QualityGrandTotal(
siteCount: null == siteCount ? _self.siteCount : siteCount // ignore: cast_nullable_to_non_nullable
as int,testsTotal: null == testsTotal ? _self.testsTotal : testsTotal // ignore: cast_nullable_to_non_nullable
as String,collectedTotal: null == collectedTotal ? _self.collectedTotal : collectedTotal // ignore: cast_nullable_to_non_nullable
as String,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as String,testsPending: null == testsPending ? _self.testsPending : testsPending // ignore: cast_nullable_to_non_nullable
as String,testsTotalInclusive: null == testsTotalInclusive ? _self.testsTotalInclusive : testsTotalInclusive // ignore: cast_nullable_to_non_nullable
as String,remainingInclusive: null == remainingInclusive ? _self.remainingInclusive : remainingInclusive // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
