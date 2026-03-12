// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hotel_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Hotel _$HotelFromJson(Map<String, dynamic> json) => _Hotel(
  hotelId: json['hotelId'] as String,
  tripId: json['tripId'] as String,
  name: json['name'] as String,
  address: json['address'] as String,
  checkIn: DateTime.parse(json['checkIn'] as String),
  checkOut: DateTime.parse(json['checkOut'] as String),
  bookingReference: json['bookingReference'] as String?,
  bookingLink: json['bookingLink'] as String?,
  hotelImage: json['hotelImage'] as String?,
);

Map<String, dynamic> _$HotelToJson(_Hotel instance) => <String, dynamic>{
  'hotelId': instance.hotelId,
  'tripId': instance.tripId,
  'name': instance.name,
  'address': instance.address,
  'checkIn': instance.checkIn.toIso8601String(),
  'checkOut': instance.checkOut.toIso8601String(),
  'bookingReference': instance.bookingReference,
  'bookingLink': instance.bookingLink,
  'hotelImage': instance.hotelImage,
};
