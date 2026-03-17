import 'dart:async';
import './firestore_provider.dart';
import '../models/expense_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ExpenseState {
  final List<Expense> items;
  final double exchangeRate;

  const ExpenseState({required this.items, this.exchangeRate = 0.215});

  ExpenseState copyWith({List<Expense>? items, double? exchangeRate}) =>
      ExpenseState(
        items: items ?? this.items,
        exchangeRate: exchangeRate ?? this.exchangeRate,
      );
}

class ExpenseNotifier extends AsyncNotifier<ExpenseState> {
  @override
  FutureOr<ExpenseState> build() {
    return _listenToFirestore('trip-001');
  }

  Future<ExpenseState> _listenToFirestore(String tripId) {
    final firestore = ref.watch(firestoreServiceProvider);
    final completer = Completer<ExpenseState>();

    firestore.getExpenses(tripId).listen((items) {
      final newState = ExpenseState(items: items);
      state = AsyncValue.data(newState);
      if (!completer.isCompleted) completer.complete(newState);
    });

    return completer.future;
  }

  Future<void> add(Expense item, String tripId) async {
    await ref.read(firestoreServiceProvider).saveExpense(tripId, item);
  }

  Future<void> updateItem(Expense item, String tripId) async {
    await ref.read(firestoreServiceProvider).saveExpense(tripId, item);
  }

  Future<void> remove(String expenseId, String tripId) async {
    await ref.read(firestoreServiceProvider).deleteExpense(tripId, expenseId);
  }

  Future<void> toggleSettled(Expense item, String tripId) async {
    final updated = item.copyWith(isSettled: !item.isSettled);
    await ref.read(firestoreServiceProvider).saveExpense(tripId, updated);
  }
}

final expenseProvider =
    AsyncNotifierProvider.autoDispose<ExpenseNotifier, ExpenseState>(
      ExpenseNotifier.new,
    );
