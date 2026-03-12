import 'package:freezed_annotation/freezed_annotation.dart';

part 'shopping_item_model.freezed.dart';
part 'shopping_item_model.g.dart';

@freezed
sealed class ShoppingItem with _$ShoppingItem {
  const factory ShoppingItem({
    required String id,
    required String tripId,
    required String name,             // 商品名稱
    required String category,         // 分類 (藥妝、零食、伴手禮、動漫周邊、服飾、其他)
    
    // 自用或代購
    @Default(false) bool isProxy,     // true: 代購, false: 自用
    String? proxyName,                // 代購對象
    
    // 金額與狀態
    double? expectedPrice,            // 預期價格
    @Default('JPY') String currency,  // 預設 'JPY'
    @Default(false) bool isPurchased, // 是否已買到
    
    // 進階選填
    String? location,                 // 購買地點名稱
    String? placeId,                  // Google Place ID
    double? lat,                      // 緯度
    double? lng,                      // 經度
    String? googleMapUrl,             // 地圖連結
    String? shopBookmarkId,           // 關聯的口袋店家 ID (Legacy)
    String? referenceUrl,             // 參考網址或圖片連結
    required DateTime createdAt,
  }) = _ShoppingItem;

  factory ShoppingItem.fromJson(Map<String, dynamic> json) =>
      _$ShoppingItemFromJson(json);
}
