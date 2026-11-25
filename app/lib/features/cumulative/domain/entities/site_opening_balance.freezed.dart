// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'site_opening_balance.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SiteOpeningBalance {

 String get siteId; DateTime get cutoffDate;/// `C`: works from project start to the cutoff.
 String get worksToCutoff;/// `D`: settled to balance budget 1.
 String get settledFirst;/// `E`: settled at the second balance.
 String get settledSecond; String? get sourceNote;
/// Create a copy of SiteOpeningBalance
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SiteOpeningBalanceCopyWith<SiteOpeningBalance> get copyWith => _$SiteOpeningBalanceCopyWithImpl<SiteOpeningBalance>(this as SiteOpeningBalance, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SiteOpeningBalance;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SiteOpeningBalance&&(identical(other.siteId, _this.siteId) || other.siteId == _this.siteId)&&(identical(other.cutoffDate, _this.cutoffDate) || other.cutoffDate == _this.cutoffDate)&&(identical(other.worksToCutoff, _this.worksToCutoff) || other.worksToCutoff == _this.worksToCutoff)&&(identical(other.settledFirst, _this.settledFirst) || other.settledFirst == _this.settledFirst)&&(identical(other.settledSecond, _this.settledSecond) || other.settledSecond == _this.settledSecond)&&(identical(other.sourceNote, _this.sourceNote) || other.sourceNote == _this.sourceNote));
}


@override
int get hashCode {
  final _this = this as SiteOpeningBalance;
  return Object.hash(runtimeType,_this.siteId,_this.cutoffDate,_this.worksToCutoff,_this.settledFirst,_this.settledSecond,_this.sourceNote);
}

@override
String toString() {
  final _this = this as SiteOpeningBalance;
  return 'SiteOpeningBalance(siteId: ${_this.siteId}, cutoffDate: ${_this.cutoffDate}, worksToCutoff: ${_this.worksToCutoff}, settledFirst: ${_this.settledFirst}, settledSecond: ${_this.settledSecond}, sourceNote: ${_this.sourceNote})';
}


}

/// @nodoc
abstract mixin class $SiteOpeningBalanceCopyWith<$Res>  {
  factory $SiteOpeningBalanceCopyWith(SiteOpeningBalance value, $Res Function(SiteOpeningBalance) _then) = _$SiteOpeningBalanceCopyWithImpl;
@useResult
$Res call({
 String siteId, DateTime cutoffDate, String worksToCutoff, String settledFirst, String settledSecond, String? sourceNote
});




}
/// @nodoc
class _$SiteOpeningBalanceCopyWithImpl<$Res>
    implements $SiteOpeningBalanceCopyWith<$Res> {
  _$SiteOpeningBalanceCopyWithImpl(this._self, this._then);

  final SiteOpeningBalance _self;
  final $Res Function(SiteOpeningBalance) _then;

/// Create a copy of SiteOpeningBalance
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? siteId = null,Object? cutoffDate = null,Object? worksToCutoff = null,Object? settledFirst = null,Object? settledSecond = null,Object? sourceNote = freezed,}) {
  return _then(SiteOpeningBalance(
siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,cutoffDate: null == cutoffDate ? _self.cutoffDate : cutoffDate // ignore: cast_nullable_to_non_nullable
as DateTime,worksToCutoff: null == worksToCutoff ? _self.worksToCutoff : worksToCutoff // ignore: cast_nullable_to_non_nullable
as String,settledFirst: null == settledFirst ? _self.settledFirst : settledFirst // ignore: cast_nullable_to_non_nullable
as String,settledSecond: null == settledSecond ? _self.settledSecond : settledSecond // ignore: cast_nullable_to_non_nullable
as String,sourceNote: freezed == sourceNote ? _self.sourceNote : sourceNote // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SiteOpeningBalance].
extension SiteOpeningBalancePatterns on SiteOpeningBalance {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SiteOpeningBalance value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SiteOpeningBalance() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SiteOpeningBalance value)  $default,){
final _that = this;
switch (_that) {
case _SiteOpeningBalance():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SiteOpeningBalance value)?  $default,){
final _that = this;
switch (_that) {
case _SiteOpeningBalance() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String siteId,  DateTime cutoffDate,  String worksToCutoff,  String settledFirst,  String settledSecond,  String? sourceNote)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SiteOpeningBalance() when $default != null:
return $default(_that.siteId,_that.cutoffDate,_that.worksToCutoff,_that.settledFirst,_that.settledSecond,_that.sourceNote);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String siteId,  DateTime cutoffDate,  String worksToCutoff,  String settledFirst,  String settledSecond,  String? sourceNote)  $default,) {final _that = this;
switch (_that) {
case _SiteOpeningBalance():
return $default(_that.siteId,_that.cutoffDate,_that.worksToCutoff,_that.settledFirst,_that.settledSecond,_that.sourceNote);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String siteId,  DateTime cutoffDate,  String worksToCutoff,  String settledFirst,  String settledSecond,  String? sourceNote)?  $default,) {final _that = this;
switch (_that) {
case _SiteOpeningBalance() when $default != null:
return $default(_that.siteId,_that.cutoffDate,_that.worksToCutoff,_that.settledFirst,_that.settledSecond,_that.sourceNote);case _:
  return null;

}
}

}

/// @nodoc


class _SiteOpeningBalance implements SiteOpeningBalance {
  const _SiteOpeningBalance({required this.siteId, required this.cutoffDate, required this.worksToCutoff, required this.settledFirst, required this.settledSecond, this.sourceNote});
  

@override final  String siteId;
@override final  DateTime cutoffDate;
/// `C`: works from project start to the cutoff.
@override final  String worksToCutoff;
/// `D`: settled to balance budget 1.
@override final  String settledFirst;
/// `E`: settled at the second balance.
@override final  String settledSecond;
@override final  String? sourceNote;

/// Create a copy of SiteOpeningBalance
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SiteOpeningBalanceCopyWith<_SiteOpeningBalance> get copyWith => __$SiteOpeningBalanceCopyWithImpl<_SiteOpeningBalance>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SiteOpeningBalance&&(identical(other.siteId, siteId) || other.siteId == siteId)&&(identical(other.cutoffDate, cutoffDate) || other.cutoffDate == cutoffDate)&&(identical(other.worksToCutoff, worksToCutoff) || other.worksToCutoff == worksToCutoff)&&(identical(other.settledFirst, settledFirst) || other.settledFirst == settledFirst)&&(identical(other.settledSecond, settledSecond) || other.settledSecond == settledSecond)&&(identical(other.sourceNote, sourceNote) || other.sourceNote == sourceNote));
}


@override
int get hashCode {
    return Object.hash(runtimeType,siteId,cutoffDate,worksToCutoff,settledFirst,settledSecond,sourceNote);
}

@override
String toString() {
    return 'SiteOpeningBalance(siteId: $siteId, cutoffDate: $cutoffDate, worksToCutoff: $worksToCutoff, settledFirst: $settledFirst, settledSecond: $settledSecond, sourceNote: $sourceNote)';
}


}

/// @nodoc
abstract mixin class _$SiteOpeningBalanceCopyWith<$Res> implements $SiteOpeningBalanceCopyWith<$Res> {
  factory _$SiteOpeningBalanceCopyWith(_SiteOpeningBalance value, $Res Function(_SiteOpeningBalance) _then) = __$SiteOpeningBalanceCopyWithImpl;
@override @useResult
$Res call({
 String siteId, DateTime cutoffDate, String worksToCutoff, String settledFirst, String settledSecond, String? sourceNote
});




}
/// @nodoc
class __$SiteOpeningBalanceCopyWithImpl<$Res>
    implements _$SiteOpeningBalanceCopyWith<$Res> {
  __$SiteOpeningBalanceCopyWithImpl(this._self, this._then);

  final _SiteOpeningBalance _self;
  final $Res Function(_SiteOpeningBalance) _then;

/// Create a copy of SiteOpeningBalance
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? siteId = null,Object? cutoffDate = null,Object? worksToCutoff = null,Object? settledFirst = null,Object? settledSecond = null,Object? sourceNote = freezed,}) {
  return _then(_SiteOpeningBalance(
siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,cutoffDate: null == cutoffDate ? _self.cutoffDate : cutoffDate // ignore: cast_nullable_to_non_nullable
as DateTime,worksToCutoff: null == worksToCutoff ? _self.worksToCutoff : worksToCutoff // ignore: cast_nullable_to_non_nullable
as String,settledFirst: null == settledFirst ? _self.settledFirst : settledFirst // ignore: cast_nullable_to_non_nullable
as String,settledSecond: null == settledSecond ? _self.settledSecond : settledSecond // ignore: cast_nullable_to_non_nullable
as String,sourceNote: freezed == sourceNote ? _self.sourceNote : sourceNote // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
