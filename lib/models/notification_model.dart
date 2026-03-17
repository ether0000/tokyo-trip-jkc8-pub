import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_model.freezed.dart';
part 'notification_model.g.dart';

@freezed
sealed class Notification with _$Notification {
  const factory Notification({
    required String notificationId,
    required String userId,
    required String type,
    required String title,
    required DateTime time,
    @Default(false) bool isRead,
  }) = _Notification;

  factory Notification.fromJson(Map<String, dynamic> json) =>
      _$NotificationFromJson(json);
}
