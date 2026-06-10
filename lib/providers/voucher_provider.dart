import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import './firestore_provider.dart';
import '../models/voucher_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class VoucherNotifier extends AsyncNotifier<List<Voucher>> {
  StreamSubscription<List<Voucher>>? _subscription;

  @override
  FutureOr<List<Voucher>> build() {
    ref.onDispose(() => _subscription?.cancel());
    return _listenToFirestore('trip-001');
  }

  Future<List<Voucher>> _listenToFirestore(String tripId) {
    final firestore = ref.watch(firestoreServiceProvider);
    final completer = Completer<List<Voucher>>();

    _subscription?.cancel();
    _subscription = firestore.getVouchers(tripId).listen((items) {
      state = AsyncValue.data(items);
      if (!completer.isCompleted) completer.complete(items);
    }, onError: (err, stack) {
      state = AsyncValue.error(err, stack);
      if (!completer.isCompleted) completer.completeError(err, stack);
    });

    return completer.future;
  }

  Future<void> add(
    Voucher item, [
    Uint8List? pickedBytes,
    String? fileName,
  ]) async {
    try {
      final firestore = ref.read(firestoreServiceProvider);
      var toSave = item;

      if (pickedBytes != null) {
        String extension = 'jpg';
        if (fileName != null && fileName.contains('.')) {
          extension = fileName.split('.').last.toLowerCase();
        }

        print(
          'Uploading voucher file for item ${item.id} (ext: $extension)...',
        );
        final uploadResult = await firestore.uploadVoucherFile(
          'trip-001',
          item.id,
          pickedBytes,
          extension,
        );

        toSave = item.copyWith(
          cloudUrl: uploadResult['url'],
          firebaseStoragePath: uploadResult['path'],
        );
        print('Upload success: path=${toSave.firebaseStoragePath}');
      }

      print('Saving voucher to Firestore: ${toSave.id}');
      await firestore.saveVoucher('trip-001', toSave);
    } catch (e) {
      print('Voucher upload error: $e');
      rethrow;
    }
  }

  Future<void> updateItem(Voucher item) async {
    try {
      await ref.read(firestoreServiceProvider).saveVoucher('trip-001', item);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> remove(String id) async {
    try {
      await ref.read(firestoreServiceProvider).deleteVoucher('trip-001', id);
    } catch (e) {
      rethrow;
    }
  }
}

final voucherProvider =
    AsyncNotifierProvider.autoDispose<VoucherNotifier, List<Voucher>>(
      VoucherNotifier.new,
    );
