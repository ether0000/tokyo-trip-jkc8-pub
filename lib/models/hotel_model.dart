import 'package:freezed_annotation/freezed_annotation.dart';

part 'hotel_model.freezed.dart';
part 'hotel_model.g.dart';

@freezed
sealed class Hotel with _$Hotel {
  const factory Hotel({
    required String hotelId,
    required String tripId,
    required String name,
    required String address,
    required DateTime checkIn,
    required DateTime checkOut,
    String? bookingReference,
    String? bookingLink,
    String? hotelImage,
  }) = _Hotel;

  factory Hotel.fromJson(Map<String, dynamic> json) => _$HotelFromJson(json);
}
