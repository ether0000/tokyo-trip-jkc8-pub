// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shopping_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ShoppingItem _$ShoppingItemFromJson(Map<String, dynamic> json) =>
    _ShoppingItem(
      id: json['id'] as String,
      tripId: json['tripId'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      creatorId: json['creatorId'] as String? ?? 'Jenny',
      creatorName: json['creatorName'] as String? ?? 'Jenny',
      isProxy: json['isProxy'] as bool? ?? false,
      proxyName: json['proxyName'] as String?,
      expectedPrice: (json['expectedPrice'] as num?)?.toDouble(),
      currency: json['currency'] as String? ?? 'JPY',
      isPurchased: json['isPurchased'] as bool? ?? false,
      location: json['location'] as String?,
      placeId: json['placeId'] as String?,
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
      googleMapUrl: json['googleMapUrl'] as String?,
      shopBookmarkId: json['shopBookmarkId'] as String?,
      referenceUrl: json['referenceUrl'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$ShoppingItemToJson(_ShoppingItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'tripId': instance.tripId,
      'name': instance.name,
      'category': instance.category,
      'creatorId': instance.creatorId,
      'creatorName': instance.creatorName,
      'isProxy': instance.isProxy,
      'proxyName': instance.proxyName,
      'expectedPrice': instance.expectedPrice,
      'currency': instance.currency,
      'isPurchased': instance.isPurchased,
      'location': instance.location,
      'placeId': instance.placeId,
      'lat': instance.lat,
      'lng': instance.lng,
      'googleMapUrl': instance.googleMapUrl,
      'shopBookmarkId': instance.shopBookmarkId,
      'referenceUrl': instance.referenceUrl,
      'createdAt': instance.createdAt.toIso8601String(),
    };
