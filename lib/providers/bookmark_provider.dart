import 'dart:async';
import './firestore_provider.dart';
import '../models/bookmark_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BookmarkNotifier extends AsyncNotifier<List<Bookmark>> {
  StreamSubscription<List<Bookmark>>? _subscription;

  @override
  FutureOr<List<Bookmark>> build() {
    ref.onDispose(() => _subscription?.cancel());
    return _listenToFirestore();
  }

  Future<List<Bookmark>> _listenToFirestore() {
    final firestore = ref.watch(firestoreServiceProvider);
    final completer = Completer<List<Bookmark>>();
    const String tripId = 'trip-001';

    _subscription?.cancel();
    _subscription = firestore.getBookmarks(tripId).listen((items) {
      state = AsyncValue.data(items);
      if (!completer.isCompleted) completer.complete(items);
    }, onError: (err, stack) {
      state = AsyncValue.error(err, stack);
      if (!completer.isCompleted) completer.completeError(err, stack);
    });

    return completer.future;
  }

  Future<void> add(Bookmark item) async {
    await ref.read(firestoreServiceProvider).saveBookmark('trip-001', item);
  }

  Future<void> updateItem(Bookmark item) async {
    await ref.read(firestoreServiceProvider).saveBookmark('trip-001', item);
  }

  Future<void> remove(String id) async {
    await ref.read(firestoreServiceProvider).deleteBookmark('trip-001', id);
  }
}

final bookmarkProvider =
    AsyncNotifierProvider.autoDispose<BookmarkNotifier, List<Bookmark>>(
      BookmarkNotifier.new,
    );
