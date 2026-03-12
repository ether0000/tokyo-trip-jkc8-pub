// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voucher_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Voucher _$VoucherFromJson(Map<String, dynamic> json) => _Voucher(
  id: json['id'] as String,
  tripId: json['tripId'] as String,
  title: json['title'] as String,
  fileType: json['fileType'] as String,
  localStoragePath: json['localStoragePath'] as String,
  uploadedById: json['uploadedById'] as String,
  uploadedAt: DateTime.parse(json['uploadedAt'] as String),
  cloudUrl: json['cloudUrl'] as String?,
  firebaseStoragePath: json['firebaseStoragePath'] as String?,
);

Map<String, dynamic> _$VoucherToJson(_Voucher instance) => <String, dynamic>{
  'id': instance.id,
  'tripId': instance.tripId,
  'title': instance.title,
  'fileType': instance.fileType,
  'localStoragePath': instance.localStoragePath,
  'uploadedById': instance.uploadedById,
  'uploadedAt': instance.uploadedAt.toIso8601String(),
  'cloudUrl': instance.cloudUrl,
  'firebaseStoragePath': instance.firebaseStoragePath,
};
