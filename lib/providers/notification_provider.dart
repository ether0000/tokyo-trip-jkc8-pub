import 'dart:async';
import 'package:tokyo_trip_planner/providers/firestore_provider.dart';
import 'package:tokyo_trip_planner/providers/auth_provider.dart';
import 'package:tokyo_trip_planner/providers/itinerary_provider.dart';
import 'package:tokyo_trip_planner/providers/settings_provider.dart';
import 'package:tokyo_trip_planner/models/notification_model.dart' as app_notif;
import 'package:tokyo_trip_planner/models/itinerary_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NotificationNotifier extends AsyncNotifier<List<app_notif.Notification>> {
  Timer? _checkTimer;
  StreamSubscription? _subscription;

  @override
  FutureOr<List<app_notif.Notification>> build() {
    print('DIAGNOSTIC: NotificationNotifier.build() starting...');
    final user = ref.watch(authProvider);
    if (user == null) {
      print(
        'DIAGNOSTIC: NotificationNotifier - USER IS NULL, returning empty list.',
      );
      return [];
    }
    print(
      'DIAGNOSTIC: NotificationNotifier - USER IS FOUND: ${user.id} (${user.name})',
    );

    ref.onDispose(() {
      print(
        'DIAGNOSTIC: NotificationNotifier.onDispose() - Cleaning up timer/subscription',
      );
      _checkTimer?.cancel();
      _subscription?.cancel();
    });

    // Watch itinerary so we re-run check when data arrives
    ref.listen(itineraryProvider, (prev, next) {
      print(
        'DIAGNOSTIC: NotificationNotifier - ITINERARY CHANGE DETECTED. Status: ${next.runtimeType}',
      );
      if (next.hasValue) {
        print(
          'DIAGNOSTIC: NotificationNotifier - Itinerary has value (${next.value?.length} items). Running scan.',
        );
        _checkForUpcomingEvents();
      }
    });

    // Watch settings to restart checker if window changes
    ref.listen(settingsProvider, (prev, next) {
      if (prev?.notificationWindow != next.notificationWindow) {
        print(
          'DIAGNOSTIC: NotificationNotifier - SETTINGS CHANGE DETECTED. Window: ${next.notificationWindow}',
        );
        _startEventChecker();
      }
    });

    // Start periodic timer
    _startEventChecker();

    return _listenToFirestore(user.id);
  }

  void _startEventChecker() {
    _checkTimer?.cancel();
    _checkTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      _checkForUpcomingEvents();
    });
  }

  Future<void> _checkForUpcomingEvents() async {
    print('DIAGNOSTIC: _checkForUpcomingEvents() ENTERED');
    if (!ref.mounted) {
      print('DIAGNOSTIC: _checkForUpcomingEvents() SKIPPED - Not mounted');
      return;
    }

    final itineraryState = ref.read(itineraryProvider);
    final itinerary = itineraryState.value ?? [];

    print(
      'DIAGNOSTIC: SCANNER - Checking for user ${ref.read(authProvider)?.id}. Itinerary State: ${itineraryState.runtimeType}, Items: ${itinerary.length}',
    );

    if (itinerary.isEmpty) {
      print(
        'DIAGNOSTIC: SCANNER - Itinerary is empty (Loading: ${itineraryState.isLoading}), skipping scan.',
      );
      return;
    }

    final settings = ref.read(settingsProvider);
    if (settings.notificationWindow <= 0) {
      print('DIAGNOSTIC: SCANNER - Notifications are DISABLED in settings.');
      return;
    }

    final now = DateTime.now();
    final targetWindowEnd = now.add(
      Duration(minutes: settings.notificationWindow),
    );

    for (final event in itinerary) {
      if (event.startTime.isAfter(now) &&
          event.startTime.isBefore(targetWindowEnd)) {
        final existingNotifications = state.value ?? [];
        final alreadyNotified = existingNotifications.any(
          (n) => n.type == 'event_reminder' && n.title.contains(event.title),
        );

        if (!alreadyNotified) {
          print('CHECKER: Triggering notification for ${event.title}');
          await _createEventNotification(event);
        }
      }
    }
  }

  Future<void> _createEventNotification(TravelEvent event) async {
    final user = ref.read(authProvider);
    if (user == null) return;

    final newNotif = app_notif.Notification(
      notificationId:
          'reminder_${event.id}_${DateTime.now().millisecondsSinceEpoch}',
      userId: user.id,
      type: 'event_reminder',
      title: '行程即將開始：${event.title}',
      time: DateTime.now(),
      isRead: false,
    );

    await ref
        .read(firestoreServiceProvider)
        .saveNotification(user.id, newNotif);
  }

  Future<List<app_notif.Notification>> _listenToFirestore(String userId) {
    final firestore = ref.watch(firestoreServiceProvider);
    final completer = Completer<List<app_notif.Notification>>();

    _subscription?.cancel();
    _subscription = firestore
        .getUserNotifications(userId)
        .listen(
          (items) {
            if (!ref.mounted) return;
            state = AsyncValue.data(items);
            if (!completer.isCompleted) completer.complete(items);
          },
          onError: (e) {
            if (!ref.mounted) return;
            if (!completer.isCompleted) completer.completeError(e);
          },
        );

    return completer.future;
  }

  Future<void> markAsRead(String notificationId) async {
    final user = ref.read(authProvider);
    if (user == null) return;

    final list = state.value ?? [];
    final item = list.firstWhere((n) => n.notificationId == notificationId);
    final updated = item.copyWith(isRead: true);
    await ref.read(firestoreServiceProvider).saveNotification(user.id, updated);
  }

  Future<void> markAllAsRead() async {
    final user = ref.read(authProvider);
    if (user == null) return;

    final list = state.value ?? [];
    for (var n in list) {
      if (!n.isRead) {
        await markAsRead(n.notificationId);
      }
    }
  }

  bool get hasUnread => (state.value ?? []).any((n) => !n.isRead);
}

final notificationProvider =
    AsyncNotifierProvider.autoDispose<
      NotificationNotifier,
      List<app_notif.Notification>
    >(NotificationNotifier.new);
