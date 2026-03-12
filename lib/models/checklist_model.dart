import 'package:freezed_annotation/freezed_annotation.dart';

part 'checklist_model.freezed.dart';
part 'checklist_model.g.dart';

@freezed
sealed class ChecklistItem with _$ChecklistItem {
  const factory ChecklistItem({
    required String id,
    required String tripId,
    required String title,
    required String type, // 'PERSONAL' | 'GROUP'
    String? category,
    String? assigneeId,
    String? ownerId,
    required bool isCompleted,
  }) = _ChecklistItem;

  factory ChecklistItem.fromJson(Map<String, dynamic> json) =>
      _$ChecklistItemFromJson(json);
}
