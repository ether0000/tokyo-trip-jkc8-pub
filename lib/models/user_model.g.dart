// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_User _$UserFromJson(Map<String, dynamic> json) => _User(
  id: json['id'] as String,
  name: json['name'] as String,
  avatarUrl: json['avatarUrl'] as String?,
  role: json['role'] as String? ?? 'member',
  phone: json['phone'] as String?,
  country: json['country'] as String?,
  passportName: json['passportName'] as String?,
  passportNumber: json['passportNumber'] as String?,
  passportExpiry: json['passportExpiry'] as String?,
  emergencyContactName: json['emergencyContactName'] as String?,
  emergencyContactPhone: json['emergencyContactPhone'] as String?,
  emergencyContactRelationship: json['emergencyContactRelationship'] as String?,
);

Map<String, dynamic> _$UserToJson(_User instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'avatarUrl': instance.avatarUrl,
  'role': instance.role,
  'phone': instance.phone,
  'country': instance.country,
  'passportName': instance.passportName,
  'passportNumber': instance.passportNumber,
  'passportExpiry': instance.passportExpiry,
  'emergencyContactName': instance.emergencyContactName,
  'emergencyContactPhone': instance.emergencyContactPhone,
  'emergencyContactRelationship': instance.emergencyContactRelationship,
};
