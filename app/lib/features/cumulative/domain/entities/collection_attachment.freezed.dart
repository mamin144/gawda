// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'collection_attachment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CollectionAttachment {

 String get id; String get collectionId; String get storagePath; String get fileName; String get mime; int get sizeBytes; String get sha256; DateTime get uploadedAt;
/// Create a copy of CollectionAttachment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CollectionAttachmentCopyWith<CollectionAttachment> get copyWith => _$CollectionAttachmentCopyWithImpl<CollectionAttachment>(this as CollectionAttachment, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CollectionAttachment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CollectionAttachment&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.collectionId, _this.collectionId) || other.collectionId == _this.collectionId)&&(identical(other.storagePath, _this.storagePath) || other.storagePath == _this.storagePath)&&(identical(other.fileName, _this.fileName) || other.fileName == _this.fileName)&&(identical(other.mime, _this.mime) || other.mime == _this.mime)&&(identical(other.sizeBytes, _this.sizeBytes) || other.sizeBytes == _this.sizeBytes)&&(identical(other.sha256, _this.sha256) || other.sha256 == _this.sha256)&&(identical(other.uploadedAt, _this.uploadedAt) || other.uploadedAt == _this.uploadedAt));
}


@override
int get hashCode {
  final _this = this as CollectionAttachment;
  return Object.hash(runtimeType,_this.id,_this.collectionId,_this.storagePath,_this.fileName,_this.mime,_this.sizeBytes,_this.sha256,_this.uploadedAt);
}

@override
String toString() {
  final _this = this as CollectionAttachment;
  return 'CollectionAttachment(id: ${_this.id}, collectionId: ${_this.collectionId}, storagePath: ${_this.storagePath}, fileName: ${_this.fileName}, mime: ${_this.mime}, sizeBytes: ${_this.sizeBytes}, sha256: ${_this.sha256}, uploadedAt: ${_this.uploadedAt})';
}


}

/// @nodoc
abstract mixin class $CollectionAttachmentCopyWith<$Res>  {
  factory $CollectionAttachmentCopyWith(CollectionAttachment value, $Res Function(CollectionAttachment) _then) = _$CollectionAttachmentCopyWithImpl;
@useResult
$Res call({
 String id, String collectionId, String storagePath, String fileName, String mime, int sizeBytes, String sha256, DateTime uploadedAt
});




}
/// @nodoc
class _$CollectionAttachmentCopyWithImpl<$Res>
    implements $CollectionAttachmentCopyWith<$Res> {
  _$CollectionAttachmentCopyWithImpl(this._self, this._then);

  final CollectionAttachment _self;
  final $Res Function(CollectionAttachment) _then;

/// Create a copy of CollectionAttachment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? collectionId = null,Object? storagePath = null,Object? fileName = null,Object? mime = null,Object? sizeBytes = null,Object? sha256 = null,Object? uploadedAt = null,}) {
  return _then(CollectionAttachment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,collectionId: null == collectionId ? _self.collectionId : collectionId // ignore: cast_nullable_to_non_nullable
as String,storagePath: null == storagePath ? _self.storagePath : storagePath // ignore: cast_nullable_to_non_nullable
as String,fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,mime: null == mime ? _self.mime : mime // ignore: cast_nullable_to_non_nullable
as String,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,sha256: null == sha256 ? _self.sha256 : sha256 // ignore: cast_nullable_to_non_nullable
as String,uploadedAt: null == uploadedAt ? _self.uploadedAt : uploadedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [CollectionAttachment].
extension CollectionAttachmentPatterns on CollectionAttachment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CollectionAttachment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CollectionAttachment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CollectionAttachment value)  $default,){
final _that = this;
switch (_that) {
case _CollectionAttachment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CollectionAttachment value)?  $default,){
final _that = this;
switch (_that) {
case _CollectionAttachment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String collectionId,  String storagePath,  String fileName,  String mime,  int sizeBytes,  String sha256,  DateTime uploadedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CollectionAttachment() when $default != null:
return $default(_that.id,_that.collectionId,_that.storagePath,_that.fileName,_that.mime,_that.sizeBytes,_that.sha256,_that.uploadedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String collectionId,  String storagePath,  String fileName,  String mime,  int sizeBytes,  String sha256,  DateTime uploadedAt)  $default,) {final _that = this;
switch (_that) {
case _CollectionAttachment():
return $default(_that.id,_that.collectionId,_that.storagePath,_that.fileName,_that.mime,_that.sizeBytes,_that.sha256,_that.uploadedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String collectionId,  String storagePath,  String fileName,  String mime,  int sizeBytes,  String sha256,  DateTime uploadedAt)?  $default,) {final _that = this;
switch (_that) {
case _CollectionAttachment() when $default != null:
return $default(_that.id,_that.collectionId,_that.storagePath,_that.fileName,_that.mime,_that.sizeBytes,_that.sha256,_that.uploadedAt);case _:
  return null;

}
}

}

/// @nodoc


class _CollectionAttachment implements CollectionAttachment {
  const _CollectionAttachment({required this.id, required this.collectionId, required this.storagePath, required this.fileName, required this.mime, required this.sizeBytes, required this.sha256, required this.uploadedAt});
  

@override final  String id;
@override final  String collectionId;
@override final  String storagePath;
@override final  String fileName;
@override final  String mime;
@override final  int sizeBytes;
@override final  String sha256;
@override final  DateTime uploadedAt;

/// Create a copy of CollectionAttachment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CollectionAttachmentCopyWith<_CollectionAttachment> get copyWith => __$CollectionAttachmentCopyWithImpl<_CollectionAttachment>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CollectionAttachment&&(identical(other.id, id) || other.id == id)&&(identical(other.collectionId, collectionId) || other.collectionId == collectionId)&&(identical(other.storagePath, storagePath) || other.storagePath == storagePath)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.mime, mime) || other.mime == mime)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.sha256, sha256) || other.sha256 == sha256)&&(identical(other.uploadedAt, uploadedAt) || other.uploadedAt == uploadedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,collectionId,storagePath,fileName,mime,sizeBytes,sha256,uploadedAt);
}

@override
String toString() {
    return 'CollectionAttachment(id: $id, collectionId: $collectionId, storagePath: $storagePath, fileName: $fileName, mime: $mime, sizeBytes: $sizeBytes, sha256: $sha256, uploadedAt: $uploadedAt)';
}


}

/// @nodoc
abstract mixin class _$CollectionAttachmentCopyWith<$Res> implements $CollectionAttachmentCopyWith<$Res> {
  factory _$CollectionAttachmentCopyWith(_CollectionAttachment value, $Res Function(_CollectionAttachment) _then) = __$CollectionAttachmentCopyWithImpl;
@override @useResult
$Res call({
 String id, String collectionId, String storagePath, String fileName, String mime, int sizeBytes, String sha256, DateTime uploadedAt
});




}
/// @nodoc
class __$CollectionAttachmentCopyWithImpl<$Res>
    implements _$CollectionAttachmentCopyWith<$Res> {
  __$CollectionAttachmentCopyWithImpl(this._self, this._then);

  final _CollectionAttachment _self;
  final $Res Function(_CollectionAttachment) _then;

/// Create a copy of CollectionAttachment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? collectionId = null,Object? storagePath = null,Object? fileName = null,Object? mime = null,Object? sizeBytes = null,Object? sha256 = null,Object? uploadedAt = null,}) {
  return _then(_CollectionAttachment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,collectionId: null == collectionId ? _self.collectionId : collectionId // ignore: cast_nullable_to_non_nullable
as String,storagePath: null == storagePath ? _self.storagePath : storagePath // ignore: cast_nullable_to_non_nullable
as String,fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,mime: null == mime ? _self.mime : mime // ignore: cast_nullable_to_non_nullable
as String,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,sha256: null == sha256 ? _self.sha256 : sha256 // ignore: cast_nullable_to_non_nullable
as String,uploadedAt: null == uploadedAt ? _self.uploadedAt : uploadedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
