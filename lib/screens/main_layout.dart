import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tokyo_trip_planner/theme/app_theme.dart';
import 'package:tokyo_trip_planner/providers/auth_provider.dart';
import 'package:tokyo_trip_planner/screens/login_screen.dart';
import 'package:tokyo_trip_planner/screens/itinerary_screen.dart';
import 'package:tokyo_trip_planner/screens/expense_screen.dart';
import 'package:tokyo_trip_planner/screens/bookmark_screen.dart';
import 'package:tokyo_trip_planner/screens/checklist_screen.dart';
import 'package:tokyo_trip_planner/screens/shopping_screen.dart';
import 'package:tokyo_trip_planner/screens/voucher_screen.dart';
import 'package:tokyo_trip_planner/screens/profile_screen.dart';
import 'package:tokyo_trip_planner/screens/trip_members_screen.dart';
import 'package:tokyo_trip_planner/screens/flights_screen.dart';
import 'package:tokyo_trip_planner/screens/hotels_screen.dart';
import 'package:tokyo_trip_planner/screens/notifications_screen.dart';
import 'package:tokyo_trip_planner/screens/settings_screen.dart';
import 'package:tokyo_trip_planner/providers/notification_provider.dart';

class MainLayoutScreen extends ConsumerStatefulWidget {
  const MainLayoutScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<MainLayoutScreen> createState() => _MainLayoutScreenState();
}

class _MainLayoutScreenState extends ConsumerState<MainLayoutScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const ItineraryScreen(),
    const ExpenseScreen(),
    const BookmarkScreen(),
    const ChecklistScreen(),
    const ShoppingScreen(),
  ];

  static const _titles = ['行程表', '記帳', '口袋店家', '行李清單', '購物清單'];

  static const _navItems = [
    (icon: Icons.map_rounded, label: '行程'),
    (icon: Icons.receipt_long_rounded, label: '記帳'),
    (icon: Icons.bookmark_rounded, label: '口袋'),
    (icon: Icons.checklist_rounded, label: '行李'),
    (icon: Icons.shopping_bag_rounded, label: '購物'),
  ];

  void _logout() {
    ref.read(authProvider.notifier).logout();
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    final notificationState = ref.watch(notificationProvider);
    final notifications = notificationState.value ?? [];
    final hasUnreadNotifs = notifications.any((n) => !n.isRead);

    print(
      'MainLayout: Building. User: ${user?.name}, Notifs: ${notifications.length}, Unread: ${notifications.where((n) => !n.isRead).length}, NotifState: ${notificationState.runtimeType}',
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        actions: [
          IconButton(
            icon: const Icon(Icons.flight_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FlightsScreen()),
            ),
            tooltip: '機票',
          ),
          IconButton(
            icon: const Icon(Icons.hotel_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HotelsScreen()),
            ),
            tooltip: '住宿',
          ),
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_none_rounded),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const NotificationsScreen(),
                  ),
                ),
                tooltip: '通知',
              ),
              if (hasUnreadNotifs)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
          // ── 使用者頭像 + PopupMenu ──
          if (user != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: PopupMenuButton<String>(
                offset: const Offset(0, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                color: AppColors.surfaceCard,
                onSelected: (val) {
                  switch (val) {
                    case 'logout':
                      _logout();
                      break;
                    case 'profile':
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ProfileScreen(),
                        ),
                      );
                      break;
                    case 'trip_members':
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const TripMembersScreen(),
                        ),
                      );
                      break;
                    case 'flights':
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const FlightsScreen(),
                        ),
                      );
                      break;
                    case 'hotels':
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const HotelsScreen()),
                      );
                      break;
                    case 'notifications':
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NotificationsScreen(),
                        ),
                      );
                      break;
                    case 'settings':
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SettingsScreen(),
                        ),
                      );
                      break;
                    case 'vouchers':
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const VoucherScreen(),
                        ),
                      );
                      break;
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    enabled: false,
                    child: Row(
                      children: [
                        _UserAvatar(
                          avatarUrl: user.avatarUrl,
                          name: user.name,
                          size: 36,
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              user.role,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  _menuItem(Icons.person_outline_rounded, 'Profile', 'profile'),
                  _menuItem(
                    Icons.group_outlined,
                    'Trip Members',
                    'trip_members',
                  ),
                  _menuItem(Icons.flight_takeoff_rounded, 'Flights', 'flights'),
                  _menuItem(Icons.hotel_rounded, 'Hotels', 'hotels'),
                  _menuItemWithBadge(
                    Icons.notifications_none_rounded,
                    'Notifications',
                    'notifications',
                    hasUnread: hasUnreadNotifs,
                  ),
                  _menuItem(Icons.settings_outlined, 'Settings', 'settings'),
                  _menuItem(
                    Icons.qr_code_scanner_rounded,
                    'Vouchers',
                    'vouchers',
                  ),
                  const PopupMenuDivider(),
                  _menuItem(
                    Icons.logout_rounded,
                    'Logout',
                    'logout',
                    color: AppColors.accent,
                  ),
                ],
                child: _UserAvatar(
                  avatarUrl: user.avatarUrl,
                  name: user.name,
                  size: 34,
                ),
              ),
            ),
        ],
      ),
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Color(0x40000000),
              blurRadius: 12,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (i) => setState(() => _currentIndex = i),
            type: BottomNavigationBarType.fixed,
            items: _navItems
                .map(
                  (item) => BottomNavigationBarItem(
                    icon: Icon(item.icon),
                    label: item.label,
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }

  PopupMenuItem<String> _menuItem(
    IconData icon,
    String label,
    String value, {
    Color? color,
  }) {
    final c = color ?? AppColors.textPrimary;
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 18, color: c),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(color: c, fontSize: 14)),
        ],
      ),
    );
  }

  PopupMenuItem<String> _menuItemWithBadge(
    IconData icon,
    String label,
    String value, {
    Color? color,
    bool hasUnread = false,
  }) {
    final c = color ?? AppColors.textPrimary;
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(icon, size: 18, color: c),
              if (hasUnread)
                Positioned(
                  top: -2,
                  right: -2,
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(color: c, fontSize: 14)),
        ],
      ),
    );
  }
}

// ── 使用者頭像 Widget ─────────────────────────────────────────────
class _UserAvatar extends StatelessWidget {
  final String? avatarUrl;
  final String name;
  final double size;

  const _UserAvatar({
    required this.avatarUrl,
    required this.name,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: AppColors.secondaryLight,
      backgroundImage: avatarUrl != null && avatarUrl!.startsWith('http')
          ? NetworkImage(avatarUrl!)
          : null,
      onBackgroundImageError:
          (avatarUrl != null && avatarUrl!.startsWith('http'))
          ? (exception, stackTrace) => print('Avatar error: $exception')
          : null,
      child:
          (avatarUrl == null ||
              avatarUrl!.isEmpty ||
              !avatarUrl!.startsWith('http'))
          ? Text(
              name.substring(0, 1),
              style: TextStyle(
                color: AppColors.surfaceCard,
                fontWeight: FontWeight.w700,
                fontSize: size * 0.4,
              ),
            )
          : null,
    );
  }
}
