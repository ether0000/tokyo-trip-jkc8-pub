import 'package:freezed_annotation/freezed_annotation.dart';

part 'voucher_model.freezed.dart';
part 'voucher_model.g.dart';

@freezed
sealed class Voucher with _$Voucher {
  const factory Voucher({
    required String id,
    required String tripId,
    required String title,
    required String fileType, // 'IMAGE' | 'PDF'
    required String localStoragePath,
    required String uploadedById,
    required DateTime uploadedAt,
    String? cloudUrl,
    String? firebaseStoragePath,
  }) = _Voucher;

  factory Voucher.fromJson(Map<String, dynamic> json) =>
      _$VoucherFromJson(json);
}
