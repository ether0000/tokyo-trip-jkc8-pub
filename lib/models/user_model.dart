import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

@freezed
sealed class User with _$User {
  const factory User({
    required String id,
    required String name,
    String? avatarUrl,
    @Default('member') String role,
    String? phone,
    String? country,
    String? passportName,
    String? passportNumber,
    String? passportExpiry,
    String? emergencyContactName,
    String? emergencyContactPhone,
    String? emergencyContactRelationship,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}
