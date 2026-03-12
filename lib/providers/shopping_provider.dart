import 'dart:async';
import './firestore_provider.dart';
import '../models/shopping_item_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ShoppingState {
  final List<ShoppingItem> items;

  const ShoppingState({required this.items});

  ShoppingState copyWith({List<ShoppingItem>? items}) =>
      ShoppingState(items: items ?? this.items);
}

class ShoppingNotifier extends AsyncNotifier<ShoppingState> {
  @override
  FutureOr<ShoppingState> build() {
    return _listenToFirestore('trip-001');
  }

  Future<ShoppingState> _listenToFirestore(String tripId) {
    final firestore = ref.watch(firestoreServiceProvider);
    final completer = Completer<ShoppingState>();

    firestore.getShoppingItems(tripId).listen((items) {
      final newState = ShoppingState(items: items);
      state = AsyncValue.data(newState);
      if (!completer.isCompleted) completer.complete(newState);
    });

    return completer.future;
  }

  Future<void> add(ShoppingItem item, String tripId) async {
    await ref.read(firestoreServiceProvider).saveShoppingItem(tripId, item);
  }

  Future<void> updateItem(ShoppingItem item, String tripId) async {
    await ref.read(firestoreServiceProvider).saveShoppingItem(tripId, item);
  }

  Future<void> remove(String itemId, String tripId) async {
    await ref.read(firestoreServiceProvider).deleteShoppingItem(tripId, itemId);
  }

  Future<void> togglePurchased(ShoppingItem item, String tripId) async {
    final updated = item.copyWith(isPurchased: !item.isPurchased);
    await ref.read(firestoreServiceProvider).saveShoppingItem(tripId, updated);
  }
}

final shoppingProvider =
    AsyncNotifierProvider.autoDispose<ShoppingNotifier, ShoppingState>(ShoppingNotifier.new);
