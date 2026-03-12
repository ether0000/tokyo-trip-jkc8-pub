import 'package:freezed_annotation/freezed_annotation.dart';
import 'user_model.dart';

part 'trip_model.freezed.dart';
part 'trip_model.g.dart';

@freezed
sealed class Trip with _$Trip {
  const factory Trip({
    required String id,
    required String title,
    required DateTime startDate,
    required DateTime endDate,
    @Default([]) List<User> members,
  }) = _Trip;

  factory Trip.fromJson(Map<String, dynamic> json) => _$TripFromJson(json);
}
