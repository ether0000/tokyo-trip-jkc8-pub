// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'voucher_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Voucher {

 String get id; String get tripId; String get title; String get fileType;// 'IMAGE' | 'PDF'
 String get localStoragePath; String get uploadedById; DateTime get uploadedAt; String? get cloudUrl; String? get firebaseStoragePath;
/// Create a copy of Voucher
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoucherCopyWith<Voucher> get copyWith => _$VoucherCopyWithImpl<Voucher>(this as Voucher, _$identity);

  /// Serializes this Voucher to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Voucher&&(identical(other.id, id) || other.id == id)&&(identical(other.tripId, tripId) || other.tripId == tripId)&&(identical(other.title, title) || other.title == title)&&(identical(other.fileType, fileType) || other.fileType == fileType)&&(identical(other.localStoragePath, localStoragePath) || other.localStoragePath == localStoragePath)&&(identical(other.uploadedById, uploadedById) || other.uploadedById == uploadedById)&&(identical(other.uploadedAt, uploadedAt) || other.uploadedAt == uploadedAt)&&(identical(other.cloudUrl, cloudUrl) || other.cloudUrl == cloudUrl)&&(identical(other.firebaseStoragePath, firebaseStoragePath) || other.firebaseStoragePath == firebaseStoragePath));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,tripId,title,fileType,localStoragePath,uploadedById,uploadedAt,cloudUrl,firebaseStoragePath);

@override
String toString() {
  return 'Voucher(id: $id, tripId: $tripId, title: $title, fileType: $fileType, localStoragePath: $localStoragePath, uploadedById: $uploadedById, uploadedAt: $uploadedAt, cloudUrl: $cloudUrl, firebaseStoragePath: $firebaseStoragePath)';
}


}

/// @nodoc
abstract mixin class $VoucherCopyWith<$Res>  {
  factory $VoucherCopyWith(Voucher value, $Res Function(Voucher) _then) = _$VoucherCopyWithImpl;
@useResult
$Res call({
 String id, String tripId, String title, String fileType, String localStoragePath, String uploadedById, DateTime uploadedAt, String? cloudUrl, String? firebaseStoragePath
});




}
/// @nodoc
class _$VoucherCopyWithImpl<$Res>
    implements $VoucherCopyWith<$Res> {
  _$VoucherCopyWithImpl(this._self, this._then);

  final Voucher _self;
  final $Res Function(Voucher) _then;

/// Create a copy of Voucher
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? tripId = null,Object? title = null,Object? fileType = null,Object? localStoragePath = null,Object? uploadedById = null,Object? uploadedAt = null,Object? cloudUrl = freezed,Object? firebaseStoragePath = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,fileType: null == fileType ? _self.fileType : fileType // ignore: cast_nullable_to_non_nullable
as String,localStoragePath: null == localStoragePath ? _self.localStoragePath : localStoragePath // ignore: cast_nullable_to_non_nullable
as String,uploadedById: null == uploadedById ? _self.uploadedById : uploadedById // ignore: cast_nullable_to_non_nullable
as String,uploadedAt: null == uploadedAt ? _self.uploadedAt : uploadedAt // ignore: cast_nullable_to_non_nullable
as DateTime,cloudUrl: freezed == cloudUrl ? _self.cloudUrl : cloudUrl // ignore: cast_nullable_to_non_nullable
as String?,firebaseStoragePath: freezed == firebaseStoragePath ? _self.firebaseStoragePath : firebaseStoragePath // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Voucher].
extension VoucherPatterns on Voucher {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Voucher value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Voucher() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Voucher value)  $default,){
final _that = this;
switch (_that) {
case _Voucher():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Voucher value)?  $default,){
final _that = this;
switch (_that) {
case _Voucher() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String tripId,  String title,  String fileType,  String localStoragePath,  String uploadedById,  DateTime uploadedAt,  String? cloudUrl,  String? firebaseStoragePath)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Voucher() when $default != null:
return $default(_that.id,_that.tripId,_that.title,_that.fileType,_that.localStoragePath,_that.uploadedById,_that.uploadedAt,_that.cloudUrl,_that.firebaseStoragePath);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String tripId,  String title,  String fileType,  String localStoragePath,  String uploadedById,  DateTime uploadedAt,  String? cloudUrl,  String? firebaseStoragePath)  $default,) {final _that = this;
switch (_that) {
case _Voucher():
return $default(_that.id,_that.tripId,_that.title,_that.fileType,_that.localStoragePath,_that.uploadedById,_that.uploadedAt,_that.cloudUrl,_that.firebaseStoragePath);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String tripId,  String title,  String fileType,  String localStoragePath,  String uploadedById,  DateTime uploadedAt,  String? cloudUrl,  String? firebaseStoragePath)?  $default,) {final _that = this;
switch (_that) {
case _Voucher() when $default != null:
return $default(_that.id,_that.tripId,_that.title,_that.fileType,_that.localStoragePath,_that.uploadedById,_that.uploadedAt,_that.cloudUrl,_that.firebaseStoragePath);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Voucher implements Voucher {
  const _Voucher({required this.id, required this.tripId, required this.title, required this.fileType, required this.localStoragePath, required this.uploadedById, required this.uploadedAt, this.cloudUrl, this.firebaseStoragePath});
  factory _Voucher.fromJson(Map<String, dynamic> json) => _$VoucherFromJson(json);

@override final  String id;
@override final  String tripId;
@override final  String title;
@override final  String fileType;
// 'IMAGE' | 'PDF'
@override final  String localStoragePath;
@override final  String uploadedById;
@override final  DateTime uploadedAt;
@override final  String? cloudUrl;
@override final  String? firebaseStoragePath;

/// Create a copy of Voucher
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VoucherCopyWith<_Voucher> get copyWith => __$VoucherCopyWithImpl<_Voucher>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VoucherToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Voucher&&(identical(other.id, id) || other.id == id)&&(identical(other.tripId, tripId) || other.tripId == tripId)&&(identical(other.title, title) || other.title == title)&&(identical(other.fileType, fileType) || other.fileType == fileType)&&(identical(other.localStoragePath, localStoragePath) || other.localStoragePath == localStoragePath)&&(identical(other.uploadedById, uploadedById) || other.uploadedById == uploadedById)&&(identical(other.uploadedAt, uploadedAt) || other.uploadedAt == uploadedAt)&&(identical(other.cloudUrl, cloudUrl) || other.cloudUrl == cloudUrl)&&(identical(other.firebaseStoragePath, firebaseStoragePath) || other.firebaseStoragePath == firebaseStoragePath));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,tripId,title,fileType,localStoragePath,uploadedById,uploadedAt,cloudUrl,firebaseStoragePath);

@override
String toString() {
  return 'Voucher(id: $id, tripId: $tripId, title: $title, fileType: $fileType, localStoragePath: $localStoragePath, uploadedById: $uploadedById, uploadedAt: $uploadedAt, cloudUrl: $cloudUrl, firebaseStoragePath: $firebaseStoragePath)';
}


}

/// @nodoc
abstract mixin class _$VoucherCopyWith<$Res> implements $VoucherCopyWith<$Res> {
  factory _$VoucherCopyWith(_Voucher value, $Res Function(_Voucher) _then) = __$VoucherCopyWithImpl;
@override @useResult
$Res call({
 String id, String tripId, String title, String fileType, String localStoragePath, String uploadedById, DateTime uploadedAt, String? cloudUrl, String? firebaseStoragePath
});




}
/// @nodoc
class __$VoucherCopyWithImpl<$Res>
    implements _$VoucherCopyWith<$Res> {
  __$VoucherCopyWithImpl(this._self, this._then);

  final _Voucher _self;
  final $Res Function(_Voucher) _then;

/// Create a copy of Voucher
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? tripId = null,Object? title = null,Object? fileType = null,Object? localStoragePath = null,Object? uploadedById = null,Object? uploadedAt = null,Object? cloudUrl = freezed,Object? firebaseStoragePath = freezed,}) {
  return _then(_Voucher(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,fileType: null == fileType ? _self.fileType : fileType // ignore: cast_nullable_to_non_nullable
as String,localStoragePath: null == localStoragePath ? _self.localStoragePath : localStoragePath // ignore: cast_nullable_to_non_nullable
as String,uploadedById: null == uploadedById ? _self.uploadedById : uploadedById // ignore: cast_nullable_to_non_nullable
as String,uploadedAt: null == uploadedAt ? _self.uploadedAt : uploadedAt // ignore: cast_nullable_to_non_nullable
as DateTime,cloudUrl: freezed == cloudUrl ? _self.cloudUrl : cloudUrl // ignore: cast_nullable_to_non_nullable
as String?,firebaseStoragePath: freezed == firebaseStoragePath ? _self.firebaseStoragePath : firebaseStoragePath // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
