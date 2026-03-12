// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checklist_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ChecklistItem _$ChecklistItemFromJson(Map<String, dynamic> json) =>
    _ChecklistItem(
      id: json['id'] as String,
      tripId: json['tripId'] as String,
      title: json['title'] as String,
      type: json['type'] as String,
      category: json['category'] as String?,
      assigneeId: json['assigneeId'] as String?,
      ownerId: json['ownerId'] as String?,
      isCompleted: json['isCompleted'] as bool,
    );

Map<String, dynamic> _$ChecklistItemToJson(_ChecklistItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'tripId': instance.tripId,
      'title': instance.title,
      'type': instance.type,
      'category': instance.category,
      'assigneeId': instance.assigneeId,
      'ownerId': instance.ownerId,
      'isCompleted': instance.isCompleted,
    };
