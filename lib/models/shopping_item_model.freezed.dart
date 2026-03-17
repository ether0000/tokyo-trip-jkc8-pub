// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shopping_item_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ShoppingItem {

 String get id; String get tripId; String get name;// 商品名稱
 String get category;// 分類
// 使用者標記
 String get creatorId;// 建立者 ID
 String get creatorName;// 建立者名稱
// 自用或代購
 bool get isProxy;// true: 代購, false: 自用
 String? get proxyName;// 代購對象
// 金額與狀態
 double? get expectedPrice;// 預期價格
 String get currency;// 預設 'JPY'
 bool get isPurchased;// 是否已買到
// 進階選填
 String? get location;// 購買地點名稱
 String? get placeId;// Google Place ID
 double? get lat;// 緯度
 double? get lng;// 經度
 String? get googleMapUrl;// 地圖連結
 String? get shopBookmarkId;// 關聯的口袋店家 ID (Legacy)
 String? get referenceUrl;// 參考網址或圖片連結
 DateTime get createdAt;
/// Create a copy of ShoppingItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShoppingItemCopyWith<ShoppingItem> get copyWith => _$ShoppingItemCopyWithImpl<ShoppingItem>(this as ShoppingItem, _$identity);

  /// Serializes this ShoppingItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShoppingItem&&(identical(other.id, id) || other.id == id)&&(identical(other.tripId, tripId) || other.tripId == tripId)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.creatorId, creatorId) || other.creatorId == creatorId)&&(identical(other.creatorName, creatorName) || other.creatorName == creatorName)&&(identical(other.isProxy, isProxy) || other.isProxy == isProxy)&&(identical(other.proxyName, proxyName) || other.proxyName == proxyName)&&(identical(other.expectedPrice, expectedPrice) || other.expectedPrice == expectedPrice)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.isPurchased, isPurchased) || other.isPurchased == isPurchased)&&(identical(other.location, location) || other.location == location)&&(identical(other.placeId, placeId) || other.placeId == placeId)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng)&&(identical(other.googleMapUrl, googleMapUrl) || other.googleMapUrl == googleMapUrl)&&(identical(other.shopBookmarkId, shopBookmarkId) || other.shopBookmarkId == shopBookmarkId)&&(identical(other.referenceUrl, referenceUrl) || other.referenceUrl == referenceUrl)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,tripId,name,category,creatorId,creatorName,isProxy,proxyName,expectedPrice,currency,isPurchased,location,placeId,lat,lng,googleMapUrl,shopBookmarkId,referenceUrl,createdAt]);

@override
String toString() {
  return 'ShoppingItem(id: $id, tripId: $tripId, name: $name, category: $category, creatorId: $creatorId, creatorName: $creatorName, isProxy: $isProxy, proxyName: $proxyName, expectedPrice: $expectedPrice, currency: $currency, isPurchased: $isPurchased, location: $location, placeId: $placeId, lat: $lat, lng: $lng, googleMapUrl: $googleMapUrl, shopBookmarkId: $shopBookmarkId, referenceUrl: $referenceUrl, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $ShoppingItemCopyWith<$Res>  {
  factory $ShoppingItemCopyWith(ShoppingItem value, $Res Function(ShoppingItem) _then) = _$ShoppingItemCopyWithImpl;
@useResult
$Res call({
 String id, String tripId, String name, String category, String creatorId, String creatorName, bool isProxy, String? proxyName, double? expectedPrice, String currency, bool isPurchased, String? location, String? placeId, double? lat, double? lng, String? googleMapUrl, String? shopBookmarkId, String? referenceUrl, DateTime createdAt
});




}
/// @nodoc
class _$ShoppingItemCopyWithImpl<$Res>
    implements $ShoppingItemCopyWith<$Res> {
  _$ShoppingItemCopyWithImpl(this._self, this._then);

  final ShoppingItem _self;
  final $Res Function(ShoppingItem) _then;

/// Create a copy of ShoppingItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? tripId = null,Object? name = null,Object? category = null,Object? creatorId = null,Object? creatorName = null,Object? isProxy = null,Object? proxyName = freezed,Object? expectedPrice = freezed,Object? currency = null,Object? isPurchased = null,Object? location = freezed,Object? placeId = freezed,Object? lat = freezed,Object? lng = freezed,Object? googleMapUrl = freezed,Object? shopBookmarkId = freezed,Object? referenceUrl = freezed,Object? createdAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,creatorId: null == creatorId ? _self.creatorId : creatorId // ignore: cast_nullable_to_non_nullable
as String,creatorName: null == creatorName ? _self.creatorName : creatorName // ignore: cast_nullable_to_non_nullable
as String,isProxy: null == isProxy ? _self.isProxy : isProxy // ignore: cast_nullable_to_non_nullable
as bool,proxyName: freezed == proxyName ? _self.proxyName : proxyName // ignore: cast_nullable_to_non_nullable
as String?,expectedPrice: freezed == expectedPrice ? _self.expectedPrice : expectedPrice // ignore: cast_nullable_to_non_nullable
as double?,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,isPurchased: null == isPurchased ? _self.isPurchased : isPurchased // ignore: cast_nullable_to_non_nullable
as bool,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,placeId: freezed == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String?,lat: freezed == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double?,lng: freezed == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double?,googleMapUrl: freezed == googleMapUrl ? _self.googleMapUrl : googleMapUrl // ignore: cast_nullable_to_non_nullable
as String?,shopBookmarkId: freezed == shopBookmarkId ? _self.shopBookmarkId : shopBookmarkId // ignore: cast_nullable_to_non_nullable
as String?,referenceUrl: freezed == referenceUrl ? _self.referenceUrl : referenceUrl // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [ShoppingItem].
extension ShoppingItemPatterns on ShoppingItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShoppingItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShoppingItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShoppingItem value)  $default,){
final _that = this;
switch (_that) {
case _ShoppingItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShoppingItem value)?  $default,){
final _that = this;
switch (_that) {
case _ShoppingItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String tripId,  String name,  String category,  String creatorId,  String creatorName,  bool isProxy,  String? proxyName,  double? expectedPrice,  String currency,  bool isPurchased,  String? location,  String? placeId,  double? lat,  double? lng,  String? googleMapUrl,  String? shopBookmarkId,  String? referenceUrl,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShoppingItem() when $default != null:
return $default(_that.id,_that.tripId,_that.name,_that.category,_that.creatorId,_that.creatorName,_that.isProxy,_that.proxyName,_that.expectedPrice,_that.currency,_that.isPurchased,_that.location,_that.placeId,_that.lat,_that.lng,_that.googleMapUrl,_that.shopBookmarkId,_that.referenceUrl,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String tripId,  String name,  String category,  String creatorId,  String creatorName,  bool isProxy,  String? proxyName,  double? expectedPrice,  String currency,  bool isPurchased,  String? location,  String? placeId,  double? lat,  double? lng,  String? googleMapUrl,  String? shopBookmarkId,  String? referenceUrl,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _ShoppingItem():
return $default(_that.id,_that.tripId,_that.name,_that.category,_that.creatorId,_that.creatorName,_that.isProxy,_that.proxyName,_that.expectedPrice,_that.currency,_that.isPurchased,_that.location,_that.placeId,_that.lat,_that.lng,_that.googleMapUrl,_that.shopBookmarkId,_that.referenceUrl,_that.createdAt);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String tripId,  String name,  String category,  String creatorId,  String creatorName,  bool isProxy,  String? proxyName,  double? expectedPrice,  String currency,  bool isPurchased,  String? location,  String? placeId,  double? lat,  double? lng,  String? googleMapUrl,  String? shopBookmarkId,  String? referenceUrl,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _ShoppingItem() when $default != null:
return $default(_that.id,_that.tripId,_that.name,_that.category,_that.creatorId,_that.creatorName,_that.isProxy,_that.proxyName,_that.expectedPrice,_that.currency,_that.isPurchased,_that.location,_that.placeId,_that.lat,_that.lng,_that.googleMapUrl,_that.shopBookmarkId,_that.referenceUrl,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ShoppingItem implements ShoppingItem {
  const _ShoppingItem({required this.id, required this.tripId, required this.name, required this.category, this.creatorId = 'Jenny', this.creatorName = 'Jenny', this.isProxy = false, this.proxyName, this.expectedPrice, this.currency = 'JPY', this.isPurchased = false, this.location, this.placeId, this.lat, this.lng, this.googleMapUrl, this.shopBookmarkId, this.referenceUrl, required this.createdAt});
  factory _ShoppingItem.fromJson(Map<String, dynamic> json) => _$ShoppingItemFromJson(json);

@override final  String id;
@override final  String tripId;
@override final  String name;
// 商品名稱
@override final  String category;
// 分類
// 使用者標記
@override@JsonKey() final  String creatorId;
// 建立者 ID
@override@JsonKey() final  String creatorName;
// 建立者名稱
// 自用或代購
@override@JsonKey() final  bool isProxy;
// true: 代購, false: 自用
@override final  String? proxyName;
// 代購對象
// 金額與狀態
@override final  double? expectedPrice;
// 預期價格
@override@JsonKey() final  String currency;
// 預設 'JPY'
@override@JsonKey() final  bool isPurchased;
// 是否已買到
// 進階選填
@override final  String? location;
// 購買地點名稱
@override final  String? placeId;
// Google Place ID
@override final  double? lat;
// 緯度
@override final  double? lng;
// 經度
@override final  String? googleMapUrl;
// 地圖連結
@override final  String? shopBookmarkId;
// 關聯的口袋店家 ID (Legacy)
@override final  String? referenceUrl;
// 參考網址或圖片連結
@override final  DateTime createdAt;

/// Create a copy of ShoppingItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShoppingItemCopyWith<_ShoppingItem> get copyWith => __$ShoppingItemCopyWithImpl<_ShoppingItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShoppingItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShoppingItem&&(identical(other.id, id) || other.id == id)&&(identical(other.tripId, tripId) || other.tripId == tripId)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.creatorId, creatorId) || other.creatorId == creatorId)&&(identical(other.creatorName, creatorName) || other.creatorName == creatorName)&&(identical(other.isProxy, isProxy) || other.isProxy == isProxy)&&(identical(other.proxyName, proxyName) || other.proxyName == proxyName)&&(identical(other.expectedPrice, expectedPrice) || other.expectedPrice == expectedPrice)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.isPurchased, isPurchased) || other.isPurchased == isPurchased)&&(identical(other.location, location) || other.location == location)&&(identical(other.placeId, placeId) || other.placeId == placeId)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng)&&(identical(other.googleMapUrl, googleMapUrl) || other.googleMapUrl == googleMapUrl)&&(identical(other.shopBookmarkId, shopBookmarkId) || other.shopBookmarkId == shopBookmarkId)&&(identical(other.referenceUrl, referenceUrl) || other.referenceUrl == referenceUrl)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,tripId,name,category,creatorId,creatorName,isProxy,proxyName,expectedPrice,currency,isPurchased,location,placeId,lat,lng,googleMapUrl,shopBookmarkId,referenceUrl,createdAt]);

@override
String toString() {
  return 'ShoppingItem(id: $id, tripId: $tripId, name: $name, category: $category, creatorId: $creatorId, creatorName: $creatorName, isProxy: $isProxy, proxyName: $proxyName, expectedPrice: $expectedPrice, currency: $currency, isPurchased: $isPurchased, location: $location, placeId: $placeId, lat: $lat, lng: $lng, googleMapUrl: $googleMapUrl, shopBookmarkId: $shopBookmarkId, referenceUrl: $referenceUrl, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$ShoppingItemCopyWith<$Res> implements $ShoppingItemCopyWith<$Res> {
  factory _$ShoppingItemCopyWith(_ShoppingItem value, $Res Function(_ShoppingItem) _then) = __$ShoppingItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String tripId, String name, String category, String creatorId, String creatorName, bool isProxy, String? proxyName, double? expectedPrice, String currency, bool isPurchased, String? location, String? placeId, double? lat, double? lng, String? googleMapUrl, String? shopBookmarkId, String? referenceUrl, DateTime createdAt
});




}
/// @nodoc
class __$ShoppingItemCopyWithImpl<$Res>
    implements _$ShoppingItemCopyWith<$Res> {
  __$ShoppingItemCopyWithImpl(this._self, this._then);

  final _ShoppingItem _self;
  final $Res Function(_ShoppingItem) _then;

/// Create a copy of ShoppingItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? tripId = null,Object? name = null,Object? category = null,Object? creatorId = null,Object? creatorName = null,Object? isProxy = null,Object? proxyName = freezed,Object? expectedPrice = freezed,Object? currency = null,Object? isPurchased = null,Object? location = freezed,Object? placeId = freezed,Object? lat = freezed,Object? lng = freezed,Object? googleMapUrl = freezed,Object? shopBookmarkId = freezed,Object? referenceUrl = freezed,Object? createdAt = null,}) {
  return _then(_ShoppingItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,creatorId: null == creatorId ? _self.creatorId : creatorId // ignore: cast_nullable_to_non_nullable
as String,creatorName: null == creatorName ? _self.creatorName : creatorName // ignore: cast_nullable_to_non_nullable
as String,isProxy: null == isProxy ? _self.isProxy : isProxy // ignore: cast_nullable_to_non_nullable
as bool,proxyName: freezed == proxyName ? _self.proxyName : proxyName // ignore: cast_nullable_to_non_nullable
as String?,expectedPrice: freezed == expectedPrice ? _self.expectedPrice : expectedPrice // ignore: cast_nullable_to_non_nullable
as double?,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,isPurchased: null == isPurchased ? _self.isPurchased : isPurchased // ignore: cast_nullable_to_non_nullable
as bool,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,placeId: freezed == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String?,lat: freezed == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double?,lng: freezed == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double?,googleMapUrl: freezed == googleMapUrl ? _self.googleMapUrl : googleMapUrl // ignore: cast_nullable_to_non_nullable
as String?,shopBookmarkId: freezed == shopBookmarkId ? _self.shopBookmarkId : shopBookmarkId // ignore: cast_nullable_to_non_nullable
as String?,referenceUrl: freezed == referenceUrl ? _self.referenceUrl : referenceUrl // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
