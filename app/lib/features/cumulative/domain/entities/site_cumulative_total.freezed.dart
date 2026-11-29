// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'site_cumulative_total.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SiteCumulativeTotal {

 String get siteId; String get siteCode; String get siteName;/// `D + E`: the historically closed portion, tested and paid.
 String get openingSettled;/// `F`: the unsettled old remainder, shown but excluded from the totals.
 String get openingUnsettled;/// Approved certificate amounts dated after the site's cutoff.
 String get testsSinceCutoff;/// In review, returned and awaiting signature — on its way, not counted.
 String get testsPending;/// Receipts in the counting buckets, dated after the cutoff.
 String get collectedSinceCutoff; String get testsTotal; String get collectedTotal; String get remaining;/// [testsTotal] plus [testsPending]: the owner's inclusive figure.
 String get testsTotalInclusive;/// [testsTotalInclusive] minus [collectedTotal], signed, never clamped.
 String get remainingInclusive;
/// Create a copy of SiteCumulativeTotal
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SiteCumulativeTotalCopyWith<SiteCumulativeTotal> get copyWith => _$SiteCumulativeTotalCopyWithImpl<SiteCumulativeTotal>(this as SiteCumulativeTotal, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SiteCumulativeTotal;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SiteCumulativeTotal&&(identical(other.siteId, _this.siteId) || other.siteId == _this.siteId)&&(identical(other.siteCode, _this.siteCode) || other.siteCode == _this.siteCode)&&(identical(other.siteName, _this.siteName) || other.siteName == _this.siteName)&&(identical(other.openingSettled, _this.openingSettled) || other.openingSettled == _this.openingSettled)&&(identical(other.openingUnsettled, _this.openingUnsettled) || other.openingUnsettled == _this.openingUnsettled)&&(identical(other.testsSinceCutoff, _this.testsSinceCutoff) || other.testsSinceCutoff == _this.testsSinceCutoff)&&(identical(other.testsPending, _this.testsPending) || other.testsPending == _this.testsPending)&&(identical(other.collectedSinceCutoff, _this.collectedSinceCutoff) || other.collectedSinceCutoff == _this.collectedSinceCutoff)&&(identical(other.testsTotal, _this.testsTotal) || other.testsTotal == _this.testsTotal)&&(identical(other.collectedTotal, _this.collectedTotal) || other.collectedTotal == _this.collectedTotal)&&(identical(other.remaining, _this.remaining) || other.remaining == _this.remaining)&&(identical(other.testsTotalInclusive, _this.testsTotalInclusive) || other.testsTotalInclusive == _this.testsTotalInclusive)&&(identical(other.remainingInclusive, _this.remainingInclusive) || other.remainingInclusive == _this.remainingInclusive));
}


@override
int get hashCode {
  final _this = this as SiteCumulativeTotal;
  return Object.hash(runtimeType,_this.siteId,_this.siteCode,_this.siteName,_this.openingSettled,_this.openingUnsettled,_this.testsSinceCutoff,_this.testsPending,_this.collectedSinceCutoff,_this.testsTotal,_this.collectedTotal,_this.remaining,_this.testsTotalInclusive,_this.remainingInclusive);
}

@override
String toString() {
  final _this = this as SiteCumulativeTotal;
  return 'SiteCumulativeTotal(siteId: ${_this.siteId}, siteCode: ${_this.siteCode}, siteName: ${_this.siteName}, openingSettled: ${_this.openingSettled}, openingUnsettled: ${_this.openingUnsettled}, testsSinceCutoff: ${_this.testsSinceCutoff}, testsPending: ${_this.testsPending}, collectedSinceCutoff: ${_this.collectedSinceCutoff}, testsTotal: ${_this.testsTotal}, collectedTotal: ${_this.collectedTotal}, remaining: ${_this.remaining}, testsTotalInclusive: ${_this.testsTotalInclusive}, remainingInclusive: ${_this.remainingInclusive})';
}


}

/// @nodoc
abstract mixin class $SiteCumulativeTotalCopyWith<$Res>  {
  factory $SiteCumulativeTotalCopyWith(SiteCumulativeTotal value, $Res Function(SiteCumulativeTotal) _then) = _$SiteCumulativeTotalCopyWithImpl;
@useResult
$Res call({
 String siteId, String siteCode, String siteName, String openingSettled, String openingUnsettled, String testsSinceCutoff, String testsPending, String collectedSinceCutoff, String testsTotal, String collectedTotal, String remaining, String testsTotalInclusive, String remainingInclusive
});




}
/// @nodoc
class _$SiteCumulativeTotalCopyWithImpl<$Res>
    implements $SiteCumulativeTotalCopyWith<$Res> {
  _$SiteCumulativeTotalCopyWithImpl(this._self, this._then);

  final SiteCumulativeTotal _self;
  final $Res Function(SiteCumulativeTotal) _then;

/// Create a copy of SiteCumulativeTotal
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? siteId = null,Object? siteCode = null,Object? siteName = null,Object? openingSettled = null,Object? openingUnsettled = null,Object? testsSinceCutoff = null,Object? testsPending = null,Object? collectedSinceCutoff = null,Object? testsTotal = null,Object? collectedTotal = null,Object? remaining = null,Object? testsTotalInclusive = null,Object? remainingInclusive = null,}) {
  return _then(SiteCumulativeTotal(
siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,siteCode: null == siteCode ? _self.siteCode : siteCode // ignore: cast_nullable_to_non_nullable
as String,siteName: null == siteName ? _self.siteName : siteName // ignore: cast_nullable_to_non_nullable
as String,openingSettled: null == openingSettled ? _self.openingSettled : openingSettled // ignore: cast_nullable_to_non_nullable
as String,openingUnsettled: null == openingUnsettled ? _self.openingUnsettled : openingUnsettled // ignore: cast_nullable_to_non_nullable
as String,testsSinceCutoff: null == testsSinceCutoff ? _self.testsSinceCutoff : testsSinceCutoff // ignore: cast_nullable_to_non_nullable
as String,testsPending: null == testsPending ? _self.testsPending : testsPending // ignore: cast_nullable_to_non_nullable
as String,collectedSinceCutoff: null == collectedSinceCutoff ? _self.collectedSinceCutoff : collectedSinceCutoff // ignore: cast_nullable_to_non_nullable
as String,testsTotal: null == testsTotal ? _self.testsTotal : testsTotal // ignore: cast_nullable_to_non_nullable
as String,collectedTotal: null == collectedTotal ? _self.collectedTotal : collectedTotal // ignore: cast_nullable_to_non_nullable
as String,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as String,testsTotalInclusive: null == testsTotalInclusive ? _self.testsTotalInclusive : testsTotalInclusive // ignore: cast_nullable_to_non_nullable
as String,remainingInclusive: null == remainingInclusive ? _self.remainingInclusive : remainingInclusive // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SiteCumulativeTotal].
extension SiteCumulativeTotalPatterns on SiteCumulativeTotal {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SiteCumulativeTotal value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SiteCumulativeTotal() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SiteCumulativeTotal value)  $default,){
final _that = this;
switch (_that) {
case _SiteCumulativeTotal():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SiteCumulativeTotal value)?  $default,){
final _that = this;
switch (_that) {
case _SiteCumulativeTotal() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String siteId,  String siteCode,  String siteName,  String openingSettled,  String openingUnsettled,  String testsSinceCutoff,  String testsPending,  String collectedSinceCutoff,  String testsTotal,  String collectedTotal,  String remaining,  String testsTotalInclusive,  String remainingInclusive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SiteCumulativeTotal() when $default != null:
return $default(_that.siteId,_that.siteCode,_that.siteName,_that.openingSettled,_that.openingUnsettled,_that.testsSinceCutoff,_that.testsPending,_that.collectedSinceCutoff,_that.testsTotal,_that.collectedTotal,_that.remaining,_that.testsTotalInclusive,_that.remainingInclusive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String siteId,  String siteCode,  String siteName,  String openingSettled,  String openingUnsettled,  String testsSinceCutoff,  String testsPending,  String collectedSinceCutoff,  String testsTotal,  String collectedTotal,  String remaining,  String testsTotalInclusive,  String remainingInclusive)  $default,) {final _that = this;
switch (_that) {
case _SiteCumulativeTotal():
return $default(_that.siteId,_that.siteCode,_that.siteName,_that.openingSettled,_that.openingUnsettled,_that.testsSinceCutoff,_that.testsPending,_that.collectedSinceCutoff,_that.testsTotal,_that.collectedTotal,_that.remaining,_that.testsTotalInclusive,_that.remainingInclusive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String siteId,  String siteCode,  String siteName,  String openingSettled,  String openingUnsettled,  String testsSinceCutoff,  String testsPending,  String collectedSinceCutoff,  String testsTotal,  String collectedTotal,  String remaining,  String testsTotalInclusive,  String remainingInclusive)?  $default,) {final _that = this;
switch (_that) {
case _SiteCumulativeTotal() when $default != null:
return $default(_that.siteId,_that.siteCode,_that.siteName,_that.openingSettled,_that.openingUnsettled,_that.testsSinceCutoff,_that.testsPending,_that.collectedSinceCutoff,_that.testsTotal,_that.collectedTotal,_that.remaining,_that.testsTotalInclusive,_that.remainingInclusive);case _:
  return null;

}
}

}

/// @nodoc


class _SiteCumulativeTotal extends SiteCumulativeTotal {
  const _SiteCumulativeTotal({required this.siteId, required this.siteCode, required this.siteName, required this.openingSettled, required this.openingUnsettled, required this.testsSinceCutoff, required this.testsPending, required this.collectedSinceCutoff, required this.testsTotal, required this.collectedTotal, required this.remaining, required this.testsTotalInclusive, required this.remainingInclusive}): super._();
  

@override final  String siteId;
@override final  String siteCode;
@override final  String siteName;
/// `D + E`: the historically closed portion, tested and paid.
@override final  String openingSettled;
/// `F`: the unsettled old remainder, shown but excluded from the totals.
@override final  String openingUnsettled;
/// Approved certificate amounts dated after the site's cutoff.
@override final  String testsSinceCutoff;
/// In review, returned and awaiting signature — on its way, not counted.
@override final  String testsPending;
/// Receipts in the counting buckets, dated after the cutoff.
@override final  String collectedSinceCutoff;
@override final  String testsTotal;
@override final  String collectedTotal;
@override final  String remaining;
/// [testsTotal] plus [testsPending]: the owner's inclusive figure.
@override final  String testsTotalInclusive;
/// [testsTotalInclusive] minus [collectedTotal], signed, never clamped.
@override final  String remainingInclusive;

/// Create a copy of SiteCumulativeTotal
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SiteCumulativeTotalCopyWith<_SiteCumulativeTotal> get copyWith => __$SiteCumulativeTotalCopyWithImpl<_SiteCumulativeTotal>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SiteCumulativeTotal&&(identical(other.siteId, siteId) || other.siteId == siteId)&&(identical(other.siteCode, siteCode) || other.siteCode == siteCode)&&(identical(other.siteName, siteName) || other.siteName == siteName)&&(identical(other.openingSettled, openingSettled) || other.openingSettled == openingSettled)&&(identical(other.openingUnsettled, openingUnsettled) || other.openingUnsettled == openingUnsettled)&&(identical(other.testsSinceCutoff, testsSinceCutoff) || other.testsSinceCutoff == testsSinceCutoff)&&(identical(other.testsPending, testsPending) || other.testsPending == testsPending)&&(identical(other.collectedSinceCutoff, collectedSinceCutoff) || other.collectedSinceCutoff == collectedSinceCutoff)&&(identical(other.testsTotal, testsTotal) || other.testsTotal == testsTotal)&&(identical(other.collectedTotal, collectedTotal) || other.collectedTotal == collectedTotal)&&(identical(other.remaining, remaining) || other.remaining == remaining)&&(identical(other.testsTotalInclusive, testsTotalInclusive) || other.testsTotalInclusive == testsTotalInclusive)&&(identical(other.remainingInclusive, remainingInclusive) || other.remainingInclusive == remainingInclusive));
}


@override
int get hashCode {
    return Object.hash(runtimeType,siteId,siteCode,siteName,openingSettled,openingUnsettled,testsSinceCutoff,testsPending,collectedSinceCutoff,testsTotal,collectedTotal,remaining,testsTotalInclusive,remainingInclusive);
}

@override
String toString() {
    return 'SiteCumulativeTotal(siteId: $siteId, siteCode: $siteCode, siteName: $siteName, openingSettled: $openingSettled, openingUnsettled: $openingUnsettled, testsSinceCutoff: $testsSinceCutoff, testsPending: $testsPending, collectedSinceCutoff: $collectedSinceCutoff, testsTotal: $testsTotal, collectedTotal: $collectedTotal, remaining: $remaining, testsTotalInclusive: $testsTotalInclusive, remainingInclusive: $remainingInclusive)';
}


}

/// @nodoc
abstract mixin class _$SiteCumulativeTotalCopyWith<$Res> implements $SiteCumulativeTotalCopyWith<$Res> {
  factory _$SiteCumulativeTotalCopyWith(_SiteCumulativeTotal value, $Res Function(_SiteCumulativeTotal) _then) = __$SiteCumulativeTotalCopyWithImpl;
@override @useResult
$Res call({
 String siteId, String siteCode, String siteName, String openingSettled, String openingUnsettled, String testsSinceCutoff, String testsPending, String collectedSinceCutoff, String testsTotal, String collectedTotal, String remaining, String testsTotalInclusive, String remainingInclusive
});




}
/// @nodoc
class __$SiteCumulativeTotalCopyWithImpl<$Res>
    implements _$SiteCumulativeTotalCopyWith<$Res> {
  __$SiteCumulativeTotalCopyWithImpl(this._self, this._then);

  final _SiteCumulativeTotal _self;
  final $Res Function(_SiteCumulativeTotal) _then;

/// Create a copy of SiteCumulativeTotal
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? siteId = null,Object? siteCode = null,Object? siteName = null,Object? openingSettled = null,Object? openingUnsettled = null,Object? testsSinceCutoff = null,Object? testsPending = null,Object? collectedSinceCutoff = null,Object? testsTotal = null,Object? collectedTotal = null,Object? remaining = null,Object? testsTotalInclusive = null,Object? remainingInclusive = null,}) {
  return _then(_SiteCumulativeTotal(
siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,siteCode: null == siteCode ? _self.siteCode : siteCode // ignore: cast_nullable_to_non_nullable
as String,siteName: null == siteName ? _self.siteName : siteName // ignore: cast_nullable_to_non_nullable
as String,openingSettled: null == openingSettled ? _self.openingSettled : openingSettled // ignore: cast_nullable_to_non_nullable
as String,openingUnsettled: null == openingUnsettled ? _self.openingUnsettled : openingUnsettled // ignore: cast_nullable_to_non_nullable
as String,testsSinceCutoff: null == testsSinceCutoff ? _self.testsSinceCutoff : testsSinceCutoff // ignore: cast_nullable_to_non_nullable
as String,testsPending: null == testsPending ? _self.testsPending : testsPending // ignore: cast_nullable_to_non_nullable
as String,collectedSinceCutoff: null == collectedSinceCutoff ? _self.collectedSinceCutoff : collectedSinceCutoff // ignore: cast_nullable_to_non_nullable
as String,testsTotal: null == testsTotal ? _self.testsTotal : testsTotal // ignore: cast_nullable_to_non_nullable
as String,collectedTotal: null == collectedTotal ? _self.collectedTotal : collectedTotal // ignore: cast_nullable_to_non_nullable
as String,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as String,testsTotalInclusive: null == testsTotalInclusive ? _self.testsTotalInclusive : testsTotalInclusive // ignore: cast_nullable_to_non_nullable
as String,remainingInclusive: null == remainingInclusive ? _self.remainingInclusive : remainingInclusive // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
