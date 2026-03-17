/// Debt Simplification — Greedy Algorithm
/// 輸入每個人的 net balance，輸出最少筆轉帳清單

import '../models/expense_type.dart';
import '../models/expense_model.dart';

class DebtTransfer {
  final String fromId;
  final String toId;
  final double amount;

  const DebtTransfer({
    required this.fromId,
    required this.toId,
    required this.amount,
  });
}

class DebtSimplifier {
  /// [balances] Map<userId, netBalance>
  /// netBalance > 0  → 別人欠他
  /// netBalance < 0  → 他欠別人
  static List<DebtTransfer> simplify(Map<String, double> balances) {
    final result = <DebtTransfer>[];

    // 複製一份可變 map，過濾掉零值
    final net = Map<String, double>.from(balances)
      ..removeWhere((_, v) => v.abs() < 0.01);

    while (net.isNotEmpty) {
      // 找最大債主（被欠最多）和最大負債人（欠最多）
      final creditor = net.entries.reduce((a, b) => a.value > b.value ? a : b);
      final debtor = net.entries.reduce((a, b) => a.value < b.value ? a : b);

      if (creditor.value <= 0 || debtor.value >= 0) break;

      final transfer = creditor.value < debtor.value.abs()
          ? creditor.value
          : debtor.value.abs();

      result.add(
        DebtTransfer(
          fromId: debtor.key,
          toId: creditor.key,
          amount: double.parse(transfer.toStringAsFixed(0)),
        ),
      );

      net[creditor.key] = creditor.value - transfer;
      net[debtor.key] = debtor.value + transfer;

      net.removeWhere((_, v) => v.abs() < 0.01);
    }

    return result;
  }

  /// 從帳目列表計算每人 net balance
  /// amountTwd: 已換算台幣金額
  static Map<String, double> calcBalances({
    required List<Expense> items,
    required List<String> allUserIds,
  }) {
    final net = {for (final id in allUserIds) id: 0.0};

    for (final item in items) {
      if (item.type == ExpenseType.personal || item.isSettled) {
        continue;
      }

      final splitCount = item.splitWithIds.isEmpty
          ? 1
          : item.splitWithIds.length;
      final share = item.amountTwd / splitCount;

      // 付款人記為「已付（+）」
      net[item.paidById] = (net[item.paidById] ?? 0) + item.amountTwd;

      // 每個分攤人記為「應付（-）」
      for (final uid in item.splitWithIds) {
        net[uid] = (net[uid] ?? 0) - share;
      }
    }

    return net;
  }
}
