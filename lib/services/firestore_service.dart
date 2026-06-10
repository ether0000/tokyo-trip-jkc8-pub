import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:typed_data';
import 'dart:io';
import '../models/trip_model.dart';
import '../models/user_model.dart';
import '../models/itinerary_model.dart';
import '../models/expense_model.dart';
import '../models/voucher_model.dart';
import '../models/flight_model.dart';
import '../models/hotel_model.dart';
import '../models/user_settings_model.dart';
import '../models/bookmark_model.dart';
import '../models/checklist_model.dart';
import '../models/notification_model.dart';
import '../models/shopping_item_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // ────── User & Settings ──────

  // 儲存使用者資料
  Future<void> saveUser(User user) async {
    await _db.collection('users').doc(user.id).set(user.toJson());
  }

  Stream<User?> getUserStream(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .snapshots()
        .map((doc) => doc.exists ? User.fromJson(doc.data()!) : null);
  }

  Future<List<User>> getAllUsers() async {
    final snaps = await _db.collection('users').get();
    return snaps.docs.map((d) => User.fromJson(d.data())).toList();
  }

  Stream<List<User>> getUsersStream() {
    return _db
        .collection('users')
        .snapshots()
        .map(
          (snaps) => snaps.docs.map((d) => User.fromJson(d.data())).toList(),
        );
  }

  // 儲存使用者設定
  Future<void> saveUserSettings(String userId, UserSettings settings) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('settings')
        .doc('current')
        .set(settings.toJson());
  }

  Future<UserSettings?> getUserSettings(String userId) async {
    final doc = await _db
        .collection('users')
        .doc(userId)
        .collection('settings')
        .doc('current')
        .get();
    return doc.exists ? UserSettings.fromJson(doc.data()!) : null;
  }

  // 密碼管理 (Mock Auth Persistence)
  Future<void> saveUserPassword(String userId, String password) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('auth')
        .doc('credentials')
        .set({'password': password});
  }

  Future<String?> getUserPassword(String userId) async {
    final doc = await _db
        .collection('users')
        .doc(userId)
        .collection('auth')
        .doc('credentials')
        .get();
    if (!doc.exists) return null;
    final data = doc.data();
    return data?['password'] as String?;
  }

  // ── Trip Sub-collections (Nested) ──

  // 景點收藏 (Bookmarks)
  Future<void> saveBookmark(String tripId, Bookmark bookmark) async {
    await _db
        .collection('trips')
        .doc(tripId)
        .collection('bookmarks')
        .doc(bookmark.id)
        .set(bookmark.toJson());
  }

  Future<void> deleteBookmark(String tripId, String bookmarkId) async {
    await _db
        .collection('trips')
        .doc(tripId)
        .collection('bookmarks')
        .doc(bookmarkId)
        .delete();
  }

  Stream<List<Bookmark>> getBookmarks(String tripId) {
    return _db
        .collection('trips')
        .doc(tripId)
        .collection('bookmarks')
        .snapshots()
        .map(
          (snaps) =>
              snaps.docs.map((d) => Bookmark.fromJson(d.data())).toList(),
        );
  }

  // 行李清單 (ChecklistItems)
  Future<void> saveChecklistItem(String tripId, ChecklistItem item) async {
    await _db
        .collection('trips')
        .doc(tripId)
        .collection('checklists')
        .doc(item.id)
        .set(item.toJson());
  }

  Future<void> deleteChecklistItem(
    String tripId,
    String checklistItemId,
  ) async {
    await _db
        .collection('trips')
        .doc(tripId)
        .collection('checklists')
        .doc(checklistItemId)
        .delete();
  }

  Stream<List<ChecklistItem>> getChecklistItems(String tripId) {
    return _db
        .collection('trips')
        .doc(tripId)
        .collection('checklists')
        .snapshots()
        .map(
          (snaps) =>
              snaps.docs.map((d) => ChecklistItem.fromJson(d.data())).toList(),
        );
  }

  // 系統通知
  Stream<List<Notification>> getUserNotifications(String userId) {
    print(
      'DIAGNOSTIC: FirestoreService.getUserNotifications calling for $userId',
    );
    return _db
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .orderBy('time', descending: true)
        .snapshots()
        .map(
          (snaps) =>
              snaps.docs.map((d) => Notification.fromJson(d.data())).toList(),
        );
  }

  Future<void> saveNotification(
    String userId,
    Notification notification,
  ) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .doc(notification.notificationId)
        .set(notification.toJson());
  }

  // ────── Trip & Members ──────

  // 儲存或更新行程
  Future<void> saveTrip(Trip trip) async {
    final tripData = trip.toJson();
    // 轉換成員為 ID 陣列
    tripData['memberIds'] = trip.members.map((u) => u.id).toList();
    tripData.remove('members');
    await _db.collection('trips').doc(trip.id).set(tripData);
  }

  // 取得行程（聯集成員資料）
  Future<Trip> getTrip(String tripId) async {
    final doc = await _db.collection('trips').doc(tripId).get();
    if (!doc.exists) throw Exception('Trip not found');
    final data = doc.data()!;
    final memberIds = List<String>.from(data['memberIds'] ?? []);

    List<User> members = [];
    for (String uid in memberIds) {
      final userDoc = await _db.collection('users').doc(uid).get();
      if (userDoc.exists) members.add(User.fromJson(userDoc.data()!));
    }

    final tripMap = Map<String, dynamic>.from(data);
    tripMap['members'] = members.map((e) => e.toJson()).toList();
    return Trip.fromJson(tripMap);
  }

  // 刪除行程
  Future<void> deleteTrip(String tripId) async {
    await _db.collection('trips').doc(tripId).delete();
  }

  // ────── Trip Sub-collections (Nested) ──────

  // Itineraries
  Future<void> saveItinerary(String tripId, DailyItinerary itinerary) async {
    await _db
        .collection('trips')
        .doc(tripId)
        .collection('itineraries')
        .doc(itinerary.id)
        .set(itinerary.toJson());
  }

  Future<void> addEventTx(String tripId, String dayId, TravelEvent event) async {
    final docRef = _db
        .collection('trips')
        .doc(tripId)
        .collection('itineraries')
        .doc(dayId);
    await _db.runTransaction((transaction) async {
      final snap = await transaction.get(docRef);
      if (!snap.exists) return;
      final daily = DailyItinerary.fromJson(snap.data()!);
      final updatedEvents = [...daily.events, event];
      transaction.update(docRef, {
        'events': updatedEvents.map((e) => e.toJson()).toList(),
      });
    });
  }

  Future<void> updateEventTx(String tripId, String dayId, TravelEvent event) async {
    final docRef = _db
        .collection('trips')
        .doc(tripId)
        .collection('itineraries')
        .doc(dayId);
    await _db.runTransaction((transaction) async {
      final snap = await transaction.get(docRef);
      if (!snap.exists) return;
      final daily = DailyItinerary.fromJson(snap.data()!);
      final updatedEvents = daily.events
          .map((e) => e.id == event.id ? event : e)
          .toList();
      transaction.update(docRef, {
        'events': updatedEvents.map((e) => e.toJson()).toList(),
      });
    });
  }

  Future<void> deleteEventTx(String tripId, String dayId, String eventId) async {
    final docRef = _db
        .collection('trips')
        .doc(tripId)
        .collection('itineraries')
        .doc(dayId);
    await _db.runTransaction((transaction) async {
      final snap = await transaction.get(docRef);
      if (!snap.exists) return;
      final daily = DailyItinerary.fromJson(snap.data()!);
      final updatedEvents = daily.events.where((e) => e.id != eventId).toList();
      if (updatedEvents.isEmpty) {
        transaction.delete(docRef);
      } else {
        transaction.update(docRef, {
          'events': updatedEvents.map((e) => e.toJson()).toList(),
        });
      }
    });
  }

  Future<void> updateEventsOrderTx(
    String tripId,
    String dayId,
    List<TravelEvent> reorderedAnytimeEvents,
  ) async {
    final docRef = _db
        .collection('trips')
        .doc(tripId)
        .collection('itineraries')
        .doc(dayId);
    await _db.runTransaction((transaction) async {
      final snap = await transaction.get(docRef);
      if (!snap.exists) return;
      final daily = DailyItinerary.fromJson(snap.data()!);
      final updatedEvents = daily.events.map((e) {
        final matchedAnytime = reorderedAnytimeEvents
            .where((re) => re.id == e.id)
            .firstOrNull;
        if (matchedAnytime != null) {
          return e.copyWith(orderIndex: matchedAnytime.orderIndex);
        }
        return e;
      }).toList();
      transaction.update(docRef, {
        'events': updatedEvents.map((e) => e.toJson()).toList(),
      });
    });
  }

  Future<void> toggleTodoTx(
    String tripId,
    String dayId,
    String eventId,
    String todoId,
  ) async {
    final docRef = _db
        .collection('trips')
        .doc(tripId)
        .collection('itineraries')
        .doc(dayId);
    await _db.runTransaction((transaction) async {
      final snap = await transaction.get(docRef);
      if (!snap.exists) return;
      final daily = DailyItinerary.fromJson(snap.data()!);
      final updatedEvents = daily.events.map((e) {
        if (e.id == eventId) {
          final updatedTodos = e.todos.map((t) {
            if (t.id == todoId) {
              return t.copyWith(isCompleted: !t.isCompleted);
            }
            return t;
          }).toList();
          return e.copyWith(todos: updatedTodos);
        }
        return e;
      }).toList();
      transaction.update(docRef, {
        'events': updatedEvents.map((e) => e.toJson()).toList(),
      });
    });
  }

  Future<void> deleteItinerary(String tripId, String dayId) async {
    await _db
        .collection('trips')
        .doc(tripId)
        .collection('itineraries')
        .doc(dayId)
        .delete();
  }

  Stream<List<DailyItinerary>> getItineraries(String tripId) {
    print('DIAGNOSTIC: FirestoreService.getItineraries calling for $tripId');
    return _db
        .collection('trips')
        .doc(tripId)
        .collection('itineraries')
        .orderBy('date')
        .snapshots()
        .map(
          (snaps) =>
              snaps.docs.map((d) => DailyItinerary.fromJson(d.data())).toList(),
        );
  }

  Future<DailyItinerary?> getDetailItinerary(
    String tripId,
    String dayId,
  ) async {
    final doc = await _db
        .collection('trips')
        .doc(tripId)
        .collection('itineraries')
        .doc(dayId)
        .get();
    return doc.exists ? DailyItinerary.fromJson(doc.data()!) : null;
  }

  // Expenses
  Future<void> saveExpense(String tripId, Expense expense) async {
    await _db
        .collection('trips')
        .doc(tripId)
        .collection('expenses')
        .doc(expense.id)
        .set(expense.toJson());
  }

  Stream<List<Expense>> getExpenses(String tripId) {
    return _db
        .collection('trips')
        .doc(tripId)
        .collection('expenses')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map(
          (snaps) => snaps.docs.map((d) => Expense.fromJson(d.data())).toList(),
        );
  }

  // 刪除記帳
  Future<void> deleteExpense(String tripId, String expenseId) async {
    await _db
        .collection('trips')
        .doc(tripId)
        .collection('expenses')
        .doc(expenseId)
        .delete();
  }

  // Vouchers / Flights / Hotels
  Future<void> saveVoucher(String tripId, Voucher voucher) async {
    await _db
        .collection('trips')
        .doc(tripId)
        .collection('vouchers')
        .doc(voucher.id)
        .set(voucher.toJson());
  }

  Stream<List<Voucher>> getVouchers(String tripId) {
    return _db
        .collection('trips')
        .doc(tripId)
        .collection('vouchers')
        .orderBy('uploadedAt', descending: true)
        .snapshots()
        .map(
          (snaps) => snaps.docs.map((d) => Voucher.fromJson(d.data())).toList(),
        );
  }

  Future<void> deleteVoucher(String tripId, String voucherId) async {
    await _db
        .collection('trips')
        .doc(tripId)
        .collection('vouchers')
        .doc(voucherId)
        .delete();
  }

  Future<void> saveFlight(String tripId, Flight flight) async {
    await _db
        .collection('trips')
        .doc(tripId)
        .collection('flights')
        .doc(flight.flightId)
        .set(flight.toJson());
  }

  Future<void> deleteFlight(String tripId, String flightId) async {
    await _db
        .collection('trips')
        .doc(tripId)
        .collection('flights')
        .doc(flightId)
        .delete();
  }

  Stream<List<Flight>> getFlights(String tripId) {
    return _db
        .collection('trips')
        .doc(tripId)
        .collection('flights')
        .snapshots()
        .map(
          (snaps) => snaps.docs.map((d) => Flight.fromJson(d.data())).toList(),
        );
  }

  Future<void> saveHotel(String tripId, Hotel hotel) async {
    await _db
        .collection('trips')
        .doc(tripId)
        .collection('hotels')
        .doc(hotel.hotelId)
        .set(hotel.toJson());
  }

  Future<void> deleteHotel(String tripId, String hotelId) async {
    await _db
        .collection('trips')
        .doc(tripId)
        .collection('hotels')
        .doc(hotelId)
        .delete();
  }

  Stream<List<Hotel>> getHotels(String tripId) {
    return _db
        .collection('trips')
        .doc(tripId)
        .collection('hotels')
        .orderBy('checkIn')
        .snapshots()
        .map(
          (snaps) => snaps.docs.map((d) => Hotel.fromJson(d.data())).toList(),
        );
  }

  // Shopping Items
  Future<void> saveShoppingItem(String tripId, ShoppingItem item) async {
    await _db
        .collection('trips')
        .doc(tripId)
        .collection('shopping')
        .doc(item.id)
        .set(item.toJson());
  }

  Stream<List<ShoppingItem>> getShoppingItems(String tripId) {
    return _db
        .collection('trips')
        .doc(tripId)
        .collection('shopping')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map(
          (snaps) =>
              snaps.docs.map((d) => ShoppingItem.fromJson(d.data())).toList(),
        );
  }

  Future<void> deleteShoppingItem(String tripId, String itemId) async {
    await _db
        .collection('trips')
        .doc(tripId)
        .collection('shopping')
        .doc(itemId)
        .delete();
  }

  // ────── Storage ──────

  Future<Map<String, String>> uploadVoucherFile(
    String tripId,
    String voucherId,
    List<int> bytes,
    String extension,
  ) async {
    final path = 'trips/$tripId/vouchers/$voucherId.$extension';
    final ref = _storage.ref().child(path);

    await ref.putData(Uint8List.fromList(bytes));
    final url = await ref.getDownloadURL();

    return {'url': url, 'path': path};
  }

  Future<String> uploadAvatar(
    String userId,
    List<int> bytes,
    String extension,
  ) async {
    final path = 'users/$userId/avatar.$extension';
    final ref = _storage.ref().child(path);

    await ref.putData(Uint8List.fromList(bytes));
    final url = await ref.getDownloadURL();

    return url;
  }
}
