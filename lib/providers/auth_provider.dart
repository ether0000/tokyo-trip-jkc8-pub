import 'package:tokyo_trip_planner/providers/firestore_provider.dart';
import 'package:tokyo_trip_planner/models/user_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';

class AuthNotifier extends Notifier<User?> {
  StreamSubscription<User?>? _subscription;

  @override
  User? build() {
    print('DIAGNOSTIC: AuthNotifier.build()');
    ref.onDispose(() {
      print('DIAGNOSTIC: AuthNotifier.onDispose()');
      _subscription?.cancel();
    });
    return null;
  }

  void login(User user) {
    state = user;
    _listenToUser(user.id);
  }

  void _listenToUser(String userId) {
    _subscription?.cancel();
    _subscription = ref
        .read(firestoreServiceProvider)
        .getUserStream(userId)
        .listen((user) {
          if (!ref.mounted) return;
          if (user != null) {
            state = user;
          }
        });
  }

  void logout() {
    _subscription?.cancel();
    _subscription = null;
    state = null;
  }

  Future<void> updateProfile(User user, [List<int>? avatarBytes]) async {
    User toSave = user;

    if (avatarBytes != null) {
      final firestoreService = ref.read(firestoreServiceProvider);
      final url = await firestoreService.uploadAvatar(
        user.id,
        avatarBytes,
        'jpg',
      );
      toSave = user.copyWith(avatarUrl: url);
    }

    await ref.read(firestoreServiceProvider).saveUser(toSave);
    state = toSave;
  }

  Future<String?> updatePassword(String oldPassword, String newPassword) async {
    final user = state;
    if (user == null) return '用戶未登入';

    final firestore = ref.read(firestoreServiceProvider);

    // Mock implementation with persistence
    await Future.delayed(const Duration(seconds: 1));

    final currentStoredPwd =
        await firestore.getUserPassword(user.id) ?? 'Password123!';

    if (oldPassword != currentStoredPwd) {
      return '目前密碼不正確';
    }
    if (newPassword.length < 6) {
      return '新密碼長度至少需 6 個字元';
    }

    await firestore.saveUserPassword(user.id, newPassword);
    return null; // Success
  }
}

final authProvider = NotifierProvider<AuthNotifier, User?>(
  () => AuthNotifier(),
);
