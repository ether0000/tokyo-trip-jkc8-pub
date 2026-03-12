// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bookmark_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Bookmark _$BookmarkFromJson(Map<String, dynamic> json) => _Bookmark(
  id: json['id'] as String,
  tripId: json['tripId'] as String,
  name: json['name'] as String,
  createdById: json['createdById'] as String,
  googleMapUrl: json['googleMapUrl'] as String?,
  note: json['note'] as String?,
  googlePlaceId: json['googlePlaceId'] as String?,
  category: json['category'] as String,
  location: json['location'] as String?,
);

Map<String, dynamic> _$BookmarkToJson(_Bookmark instance) => <String, dynamic>{
  'id': instance.id,
  'tripId': instance.tripId,
  'name': instance.name,
  'createdById': instance.createdById,
  'googleMapUrl': instance.googleMapUrl,
  'note': instance.note,
  'googlePlaceId': instance.googlePlaceId,
  'category': instance.category,
  'location': instance.location,
};
