import 'package:freezed_annotation/freezed_annotation.dart';
import 'expense_type.dart';

part 'expense_model.freezed.dart';
part 'expense_model.g.dart';

@freezed
sealed class Expense with _$Expense {
  const factory Expense({
    required String id,
    required String tripId,
    required String title,
    required String paidById,
    required double amount,
    required String currency, // 'JPY' | 'TWD'
    required double amountTwd,
    required double exchangeRate,
    required ExpenseType type, // GROUP | PERSONAL
    @Default([]) List<String> splitWithIds,
    String? category,
    @Default(false) bool isSettled,
    required DateTime createdAt,
  }) = _Expense;

  factory Expense.fromJson(Map<String, dynamic> json) =>
      _$ExpenseFromJson(json);
}
