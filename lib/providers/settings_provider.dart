import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tokyo_trip_planner/providers/auth_provider.dart';
import 'package:tokyo_trip_planner/providers/firestore_provider.dart';
import '../models/user_settings_model.dart';

class SettingsNotifier extends Notifier<UserSettings> {
  @override
  UserSettings build() {
    final user = ref.watch(authProvider);
    if (user != null) {
      _loadSettings(user.id);
    }
    return const UserSettings();
  }

  Future<void> _loadSettings(String userId) async {
    final firestore = ref.read(firestoreServiceProvider);
    final settings = await firestore.getUserSettings(userId);
    if (settings != null && ref.mounted) {
      state = settings;
    }
  }

  Future<void> _saveSettings() async {
    final user = ref.read(authProvider);
    if (user != null) {
      final firestore = ref.read(firestoreServiceProvider);
      await firestore.saveUserSettings(user.id, state);
    }
  }

  void updateSettings(UserSettings newSettings) {
    state = newSettings;
    _saveSettings();
  }

  void setHidePassportInfo(bool value) {
    state = state.copyWith(hidePassportInfo: value);
    _saveSettings();
  }

  void setHideExpenseAmount(bool value) {
    state = state.copyWith(hideExpenseAmount: value);
    _saveSettings();
  }

  void setNotificationWindow(int minutes) {
    state = state.copyWith(
      notificationWindow: minutes,
      notificationsEnabled: minutes > 0,
    );
    _saveSettings();
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, UserSettings>(
  () => SettingsNotifier(),
);
