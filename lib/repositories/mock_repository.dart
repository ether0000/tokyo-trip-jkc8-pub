import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../models/trip_model.dart';
import '../models/itinerary_model.dart';
import '../models/bookmark_model.dart';
import '../models/checklist_model.dart';
import '../models/voucher_model.dart';

// Providers
final mockRepositoryProvider = Provider((ref) => MockRepository());

class MockRepository {
  // Test Users
  final List<User> testUsers = [
    const User(
      id: 'Jenny',
      name: 'User J',
      role: 'admin',
      avatarUrl: 'https://i.pravatar.cc/150?u=Jenny',
    ),
    const User(
      id: 'Kiki',
      name: 'User K',
      role: 'member',
      avatarUrl: 'https://i.pravatar.cc/150?u=Kiki',
    ),
    const User(
      id: 'Cindy',
      name: 'User C',
      role: 'member',
      avatarUrl: 'https://i.pravatar.cc/150?u=Cindy',
    ),
  ];

  // Test Trip
  Trip get mockTrip {
    return Trip(
      id: 'trip-001',
      title: '東京8天7夜',
      startDate: DateTime(2026, 7, 24),
      endDate: DateTime(2026, 7, 31),
      members: testUsers,
    );
  }

  // Itineraries
  List<DailyItinerary> get mockItineraries {
    return [
      DailyItinerary(
        id: 'day1',
        tripId: 'trip-001',
        date: DateTime(2026, 7, 24),
        dayNumber: 1,
        events: [
          TravelEvent(
            id: 'evt1',
            startTime: DateTime(2026, 7, 24, 8, 30),
            endTime: DateTime(2026, 7, 24, 12, 30),
            title: '抵達達成田機場',
            location: 'NRT',
            orderIndex: 0,
            notes: '準備換搭Skyliner',
            todos: [
              ItineraryTodo(
                id: 't1',
                title: '買 Skyliner 車票',
                assigneeId: 'Jenny',
                isCompleted: true,
              ),
              ItineraryTodo(
                id: 't2',
                title: '領取事先預訂的網卡',
                assigneeId: 'Kiki',
                isCompleted: false,
              ),
            ],
          ),
          TravelEvent(
            id: 'evt2',
            startTime: DateTime(2026, 7, 24, 14, 0),
            endTime: DateTime(2026, 7, 24, 15, 0),
            title: '飯店 Check-in',
            location: '淺草相鐵 Fresa Inn',
            orderIndex: 1,
            notes: '先放行李',
            todos: [
              ItineraryTodo(
                id: 't3',
                title: '寄放大行李',
                assigneeId: 'Jenny',
                isCompleted: true,
              ),
            ],
          ),
        ],
      ),
      DailyItinerary(
        id: 'day2',
        tripId: 'trip-001',
        date: DateTime(2026, 7, 25),
        dayNumber: 2,
        events: [
          TravelEvent(
            id: 'evt3',
            startTime: DateTime(2026, 7, 25, 9, 0),
            endTime: DateTime(2026, 7, 25, 18, 0),
            title: '東京迪士尼樂園',
            location: 'Tokyo Disneyland',
            orderIndex: 0,
            notes: '記得買FastPass',
          ),
        ],
      ),
    ];
  }

  // Bookmarks
  List<Bookmark> get mockBookmarks {
    return [
      Bookmark(
        id: 'bm1',
        tripId: 'trip-001',
        name: '敘敘苑 晴空塔店',
        createdById: 'Jenny',
        category: '美食',
      ),
      Bookmark(
        id: 'bm2',
        tripId: 'trip-001',
        name: 'Blue Bottle 咖啡',
        createdById: 'Kiki',
        category: '咖啡廳',
      ),
      Bookmark(
        id: 'bm3',
        tripId: 'trip-001',
        name: '澀谷 PARCO',
        createdById: 'Cindy',
        category: '購物',
      ),
    ];
  }

  // Checklists
  List<ChecklistItem> get mockChecklists {
    return [
      const ChecklistItem(
        id: 'cl1',
        tripId: 'trip-001',
        title: '護照正本',
        type: 'PERSONAL',
        isCompleted: true,
      ),
      const ChecklistItem(
        id: 'cl2',
        tripId: 'trip-001',
        title: '日幣現金',
        type: 'PERSONAL',
        isCompleted: false,
      ),
      const ChecklistItem(
        id: 'cl3',
        tripId: 'trip-001',
        title: '行動電源',
        type: 'PERSONAL',
        isCompleted: false,
      ),
      const ChecklistItem(
        id: 'cl4',
        tripId: 'trip-001',
        title: '醫藥包 (腸胃藥/普拿疼)',
        type: 'GROUP',
        assigneeId: 'Jenny',
        isCompleted: true,
      ),
      const ChecklistItem(
        id: 'cl5',
        tripId: 'trip-001',
        title: '萬用轉接頭 x2',
        type: 'GROUP',
        assigneeId: 'Kiki',
        isCompleted: false,
      ),
    ];
  }

  // Vouchers
  List<Voucher> get mockVouchers {
    return [
      Voucher(
        id: 'v1',
        tripId: 'trip-001',
        title: 'Skyliner 來回車票',
        fileType: 'IMAGE',
        localStoragePath: '/mock/path/skyliner.png',
        uploadedById: 'Jenny',
        uploadedAt: DateTime(2026, 7, 10),
      ),
      Voucher(
        id: 'v2',
        tripId: 'trip-001',
        title: '迪士尼電子門票',
        fileType: 'PDF',
        localStoragePath: '/mock/path/disney.pdf',
        uploadedById: 'Kiki',
        uploadedAt: DateTime(2026, 7, 15),
      ),
      Voucher(
        id: 'v3',
        tripId: 'trip-001',
        title: 'Visit Japan Web QR',
        fileType: 'IMAGE',
        localStoragePath: '/mock/path/vjw.png',
        uploadedById: 'Jenny',
        uploadedAt: DateTime(2026, 7, 20),
      ),
    ];
  }
}
