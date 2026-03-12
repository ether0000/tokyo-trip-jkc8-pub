import 'package:json_annotation/json_annotation.dart';

@JsonSerializable()
class UserSettings {
  final bool hidePassportInfo;
  final bool hideExpenseAmount;
  final bool notificationsEnabled;
  final int notificationWindow; // minutes, 0 means off

  const UserSettings({
    this.hidePassportInfo = true,
    this.hideExpenseAmount = true,
    this.notificationsEnabled = true,
    this.notificationWindow = 30,
  });

  UserSettings copyWith({
    bool? hidePassportInfo,
    bool? hideExpenseAmount,
    bool? notificationsEnabled,
    int? notificationWindow,
  }) {
    return UserSettings(
      hidePassportInfo: hidePassportInfo ?? this.hidePassportInfo,
      hideExpenseAmount: hideExpenseAmount ?? this.hideExpenseAmount,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      notificationWindow: notificationWindow ?? this.notificationWindow,
    );
  }

  factory UserSettings.fromJson(Map<String, dynamic> json) {
    return UserSettings(
      hidePassportInfo: json['hidePassportInfo'] ?? true,
      hideExpenseAmount: json['hideExpenseAmount'] ?? true,
      notificationsEnabled: json['notificationsEnabled'] ?? true,
      notificationWindow: json['notificationWindow'] ?? 30,
    );
  }

  Map<String, dynamic> toJson() => {
    'hidePassportInfo': hidePassportInfo,
    'hideExpenseAmount': hideExpenseAmount,
    'notificationsEnabled': notificationsEnabled,
    'notificationWindow': notificationWindow,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserSettings &&
          runtimeType == other.runtimeType &&
          hidePassportInfo == other.hidePassportInfo &&
          hideExpenseAmount == other.hideExpenseAmount &&
          notificationsEnabled == other.notificationsEnabled &&
          notificationWindow == other.notificationWindow;

  @override
  int get hashCode =>
      hidePassportInfo.hashCode ^
      hideExpenseAmount.hashCode ^
      notificationsEnabled.hashCode ^
      notificationWindow.hashCode;
}
