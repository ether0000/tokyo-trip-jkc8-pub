import 'dart:async';
import './firestore_provider.dart';
import '../models/checklist_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ChecklistItemNotifier extends AsyncNotifier<List<ChecklistItem>> {
  StreamSubscription<List<ChecklistItem>>? _subscription;

  @override
  FutureOr<List<ChecklistItem>> build() {
    ref.onDispose(() => _subscription?.cancel());
    return _listenToFirestore();
  }

  Future<List<ChecklistItem>> _listenToFirestore() {
    final firestore = ref.watch(firestoreServiceProvider);
    final completer = Completer<List<ChecklistItem>>();
    const String tripId = 'trip-001';

    _subscription?.cancel();
    _subscription = firestore.getChecklistItems(tripId).listen((items) {
      state = AsyncValue.data(items);
      if (!completer.isCompleted) completer.complete(items);
    }, onError: (err, stack) {
      state = AsyncValue.error(err, stack);
      if (!completer.isCompleted) completer.completeError(err, stack);
    });

    return completer.future;
  }

  Future<void> toggle(String id) async {
    final list = state.value ?? [];
    final item = list.firstWhere((c) => c.id == id);
    final updated = item.copyWith(isCompleted: !item.isCompleted);
    await ref
        .read(firestoreServiceProvider)
        .saveChecklistItem('trip-001', updated);
  }

  Future<void> add(ChecklistItem item) async {
    await ref
        .read(firestoreServiceProvider)
        .saveChecklistItem('trip-001', item);
  }

  Future<void> updateItem(ChecklistItem item) async {
    await ref
        .read(firestoreServiceProvider)
        .saveChecklistItem('trip-001', item);
  }

  Future<void> remove(String id) async {
    await ref
        .read(firestoreServiceProvider)
        .deleteChecklistItem('trip-001', id);
  }
}

final checklistProvider =
    AsyncNotifierProvider.autoDispose<
      ChecklistItemNotifier,
      List<ChecklistItem>
    >(ChecklistItemNotifier.new);
