import 'dart:async';
import './firestore_provider.dart';
import './trip_provider.dart';
import '../models/shopping_item_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import './auth_provider.dart';

class ShoppingState {
  final List<ShoppingItem> items;

  const ShoppingState({required this.items});

  ShoppingState copyWith({List<ShoppingItem>? items}) =>
      ShoppingState(items: items ?? this.items);
}

class ShoppingNotifier extends AsyncNotifier<ShoppingState> {
  @override
  FutureOr<ShoppingState> build() {
    final tripId = ref.watch(currentTripProvider);
    final user = ref.watch(authProvider);
    if (user == null) return const ShoppingState(items: []);
    return _listenToFirestore(tripId, user.id);
  }

  Future<ShoppingState> _listenToFirestore(String tripId, String userId) {
    final firestore = ref.watch(firestoreServiceProvider);
    final completer = Completer<ShoppingState>();

    final subscription = firestore.getShoppingItems(tripId).listen(
      (items) {
        // 核心隱私邏輯：僅顯示此使用者的項目
        final myItems = items.where((i) => i.creatorId == userId).toList();
        final newState = ShoppingState(items: myItems);
        state = AsyncValue.data(newState);
        if (!completer.isCompleted) completer.complete(newState);
      },
      onError: (err) {
        if (!completer.isCompleted) completer.completeError(err);
      },
    );

    ref.onDispose(() => subscription.cancel());
    return completer.future.timeout(
      const Duration(seconds: 10),
      onTimeout: () => const ShoppingState(items: []),
    );
  }

  Future<void> add(ShoppingItem item) async {
    final tripId = ref.read(currentTripProvider);
    await ref.read(firestoreServiceProvider).saveShoppingItem(tripId, item);
  }

  Future<void> updateItem(ShoppingItem item) async {
    final tripId = ref.read(currentTripProvider);
    await ref.read(firestoreServiceProvider).saveShoppingItem(tripId, item);
  }

  Future<void> remove(String itemId) async {
    final tripId = ref.read(currentTripProvider);
    await ref.read(firestoreServiceProvider).deleteShoppingItem(tripId, itemId);
  }

  Future<void> togglePurchased(ShoppingItem item) async {
    final tripId = ref.read(currentTripProvider);
    final updated = item.copyWith(isPurchased: !item.isPurchased);
    await ref.read(firestoreServiceProvider).saveShoppingItem(tripId, updated);
  }
}

final shoppingProvider =
    AsyncNotifierProvider.autoDispose<ShoppingNotifier, ShoppingState>(
      ShoppingNotifier.new,
    );
