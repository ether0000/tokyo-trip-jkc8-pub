import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:tokyo_trip_planner/models/itinerary_model.dart';
import 'package:tokyo_trip_planner/theme/app_theme.dart';
import 'package:tokyo_trip_planner/providers/itinerary_provider.dart';
import 'package:tokyo_trip_planner/providers/daily_itinerary_provider.dart';
import 'package:tokyo_trip_planner/providers/firestore_provider.dart';
import 'package:tokyo_trip_planner/providers/auth_provider.dart';
import 'package:tokyo_trip_planner/repositories/mock_repository.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tokyo_trip_planner/widgets/accordion.dart';
import 'package:tokyo_trip_planner/models/user_model.dart';
import 'package:tokyo_trip_planner/providers/user_provider.dart';
import 'package:tokyo_trip_planner/providers/places_provider.dart';
import 'package:tokyo_trip_planner/providers/trip_provider.dart';
import 'package:tokyo_trip_planner/utils/places_helper.dart';

class ItineraryScreen extends ConsumerStatefulWidget {
  const ItineraryScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ItineraryScreen> createState() => _ItineraryScreenState();
}

class _ItineraryScreenState extends ConsumerState<ItineraryScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {}); 
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final daysAsync = ref.watch(dailyItineraryProvider);
    final usersAsync = ref.watch(allUsersProvider);
    final users = usersAsync.value ?? [];
    final tripId = ref.watch(currentTripProvider);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.secondaryLight,
          unselectedLabelColor: AppColors.surfaceCard,
          indicatorColor: AppColors.secondaryLight,
          indicatorWeight: 3,
          tabs: const [
            Tab(text: '主行程'),
            Tab(text: '待辦事項'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _MainItineraryTab(daysAsync: daysAsync, users: users),
          _TodoTab(daysAsync: daysAsync, users: users),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'itinerary_fab',
        onPressed: _tabController.index == 0 
            ? () => _showEventForm(context) 
            : () => _showAddTodoForm(context),
        child: Icon(_tabController.index == 0 ? Icons.add_rounded : Icons.checklist_rounded, size: 28),
      ),
    );
  }

    void _showEventForm(
    BuildContext context, {
    String? presetDayId,
    DateTime? presetDate,
    TravelEvent? existing,
    TimeOfDay? defaultStartTime,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EventFormSheet(
        presetDayId: presetDayId,
        presetDate: presetDate,
        existing: existing,
        defaultStartTime: defaultStartTime,
        onSave: (event, savedDate, oldDayId) async {
          final tripId = ref.read(currentTripProvider);
          final dailyNotifier = ref.read(dailyItineraryProvider.notifier);
          final day = await dailyNotifier.ensureDay(savedDate, tripId);

          if (existing == null) {
            await dailyNotifier.addEvent(tripId, day.id, event);
          } else {
            if (oldDayId != null && oldDayId != day.id) {
              await dailyNotifier.deleteEvent(tripId, oldDayId, event.id);
              await dailyNotifier.addEvent(tripId, day.id, event);
            } else {
              await dailyNotifier.updateEvent(tripId, day.id, event);
            }
          }
        },
        onDelete: existing == null ? null : () async {
          final tripId = ref.read(currentTripProvider);
          final dailyNotifier = ref.read(dailyItineraryProvider.notifier);
          final actualDayIdArray = ref.read(dailyItineraryProvider).value ?? [];
          final day = actualDayIdArray.firstWhere((d) => d.events.any((e) => e.id == existing.id));
          await dailyNotifier.deleteEvent(tripId, day.id, existing.id);
        },
        currentUser: ref.read(authProvider),
        users: ref.read(allUsersProvider).value ?? [],
      ),
    );
  }

  void _showAddTodoForm(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddTodoSheet(
        onSave: (todo, eventId, dayId) async {
          final tripId = ref.read(currentTripProvider);
          final dailyNotifier = ref.read(dailyItineraryProvider.notifier);
          final days = ref.read(dailyItineraryProvider).value ?? [];
          final day = days.firstWhere((d) => d.id == dayId);
          final event = day.events.firstWhere((e) => e.id == eventId);
          
          final updatedEvent = event.copyWith(
            todos: [...event.todos, todo],
          );
          await dailyNotifier.updateEvent(tripId, dayId, updatedEvent);
        },
        users: ref.read(allUsersProvider).value ?? [],
        itineraries: ref.read(dailyItineraryProvider).value ?? [],
      ),
    );
  }
}

// ── 主行程分頁 ───────────────────────────────────────────────────
class _MainItineraryTab extends StatelessWidget {
  final AsyncValue<List<DailyVm>> daysAsync;
  final List<User> users;

  const _MainItineraryTab({required this.daysAsync, required this.users});

  @override
  Widget build(BuildContext context) {
    return daysAsync.when(
      data: (allDays) {
        if (allDays.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('assets/empty_itinerary.png', width: 200),
                const SizedBox(height: 20),
                const Text('尚無行程，準備好開始冒險了嗎？', style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                const Text('點擊右下角 + 號建立第一個行程', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 80),
          itemCount: allDays.length,
          itemBuilder: (context, index) {
            final daily = allDays[index];
            final dateStr = DateFormat('MM/dd (E)', 'zh_TW').format(daily.date);
            final title = 'Day ${daily.dayNumber}  ·  $dateStr';
            final events = daily.events.toList();
            final timedEvents = events.where((e) => !e.isAnytime).toList()
                ..sort((a, b) => a.startTime.compareTo(b.startTime));
            final anytimeEvents = events.where((e) => e.isAnytime).toList()
                ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

            final lastEventEndTime = timedEvents.isEmpty ? null : TimeOfDay.fromDateTime(timedEvents.last.endTime);

            return Accordion(
              key: ValueKey(daily.id),
              title: title,
              initiallyExpanded: index == 0 || (index < allDays.length && allDays[index].events.isNotEmpty),
              trailing: IconButton(
                icon: const Icon(Icons.add_circle_outline_rounded, size: 20, color: AppColors.primary),
                onPressed: () => (context.findAncestorStateOfType<_ItineraryScreenState>())?._showEventForm(
                  context, 
                  presetDayId: daily.id, 
                  presetDate: daily.date,
                  defaultStartTime: lastEventEndTime,
                ),
              ),
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (events.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Column(
                        children: [
                          Opacity(
                            opacity: 0.5,
                            child: Image.asset('assets/empty_itinerary.png', width: 120),
                          ),
                          const SizedBox(height: 12),
                          const Text('今天還沒有安排呢！', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                        ],
                      ),
                    ),
                  if (timedEvents.isNotEmpty) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                      child: Text('🕒 時間行程 (Timed Activities)', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textSecondary, fontSize: 13)),
                    ),
                    ...timedEvents.map((e) => _EventTile(
                          key: ValueKey(e.id),
                          event: e,
                          dayId: daily.id,
                          users: users,
                        )),
                  ],
                  if (anytimeEvents.isNotEmpty) ...[
                    const Padding(
                      padding: EdgeInsets.only(top: 16, bottom: 8, left: 4, right: 4),
                      child: Text('📍 無時間行程 (Anytime)', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textSecondary, fontSize: 13)),
                    ),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: anytimeEvents.length,
                      itemBuilder: (context, index) {
                        final e = anytimeEvents[index];
                        return _EventTile(
                          key: ValueKey(e.id),
                          event: e,
                          dayId: daily.id,
                          users: users,
                        );
                      },
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }
}

// ── 待辦事項分頁 ─────────────────────────────────────────────────
// ── 待辦事項分頁 ─────────────────────────────────────────────────
class _TodoTab extends ConsumerStatefulWidget {
  final AsyncValue<List<DailyVm>> daysAsync;
  final List<User> users;

  const _TodoTab({required this.daysAsync, required this.users});

  @override
  ConsumerState<_TodoTab> createState() => _TodoTabState();
}

class _TodoTabState extends ConsumerState<_TodoTab> {
  String? _selectedDayId; // null = 全部
  String? _selectedAssigneeId; // null = 全部

  @override
  Widget build(BuildContext context) {
    return widget.daysAsync.when(
      data: (days) {
        final allTodos = <Map<String, dynamic>>[];
        for (final day in days) {
          if (_selectedDayId != null && day.id != _selectedDayId) continue;
          
          for (final event in day.events) {
            for (final todo in event.todos) {
              if (_selectedAssigneeId != null && todo.assigneeId != _selectedAssigneeId) continue;
              
              allTodos.add({
                'todo': todo,
                'event': event,
                'dayId': day.id,
              });
            }
          }
        }

        return Column(
          children: [
            // ── 過濾欄 ──
            Container(
              color: AppColors.background,
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: [
                  // 日期過濾
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: const Text('全部日期'),
                          selected: _selectedDayId == null,
                          onSelected: (val) => setState(() => _selectedDayId = null),
                          selectedColor: AppColors.secondary,
                          labelStyle: TextStyle(color: _selectedDayId == null ? Colors.white : AppColors.textPrimary, fontSize: 12),
                        ),
                        const SizedBox(width: 8),
                        ...days.map((day) {
                          final isSel = _selectedDayId == day.id;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(DateFormat('MM/dd').format(day.date)),
                              selected: isSel,
                              onSelected: (val) => setState(() => _selectedDayId = val ? day.id : null),
                              selectedColor: AppColors.secondary,
                              labelStyle: TextStyle(color: isSel ? Colors.white : AppColors.textPrimary, fontSize: 12),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  // 負責人過濾
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => setState(() => _selectedAssigneeId = null),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: _selectedAssigneeId == null ? AppColors.primary : AppColors.surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.divider),
                            ),
                            child: Text('所有人', style: TextStyle(color: _selectedAssigneeId == null ? Colors.white : AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ...widget.users.map((u) {
                          final isSel = _selectedAssigneeId == u.id;
                          return Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedAssigneeId = isSel ? null : u.id),
                              child: Column(
                                children: [
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundColor: isSel ? AppColors.secondary : Colors.transparent,
                                    child: CircleAvatar(
                                      radius: 16,
                                      backgroundImage: NetworkImage(u.avatarUrl ?? 'https://ui-avatars.com/api/?name=${u.name}'),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(u.name, style: TextStyle(fontSize: 10, color: isSel ? AppColors.secondary : AppColors.textMuted, fontWeight: isSel ? FontWeight.bold : FontWeight.normal)),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // ── 列表 ──
            Expanded(
              child: allTodos.isEmpty
                  ? const Center(child: Text('找不到符合條件的待辦事項', style: TextStyle(color: AppColors.textMuted)))
                  : ListView.builder(
                      padding: const EdgeInsets.only(top: 8, bottom: 80),
                      itemCount: allTodos.length,
                      itemBuilder: (context, index) {
                        final item = allTodos[index];
                        return _TodoItem(
                          todo: item['todo'],
                          event: item['event'],
                          dayId: item['dayId'],
                          users: widget.users,
                        );
                      },
                    ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }
}

// ── 單個待辦事項 ──────────────────────────────────────────────────
class _TodoItem extends ConsumerWidget {
  final ItineraryTodo todo;
  final TravelEvent event;
  final String dayId;
  final List<User> users;

  const _TodoItem({
    required this.todo,
    required this.event,
    required this.dayId,
    required this.users,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assignee = users.where((u) => u.id == todo.assigneeId).firstOrNull;

    return ListTile(
      leading: Checkbox(
        value: todo.isCompleted,
        onChanged: (_) {
          final tripId = ref.read(currentTripProvider);
          ref.read(dailyItineraryProvider.notifier).toggleTodo(tripId, dayId, event.id, todo.id);
        },
        activeColor: AppColors.secondary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      title: Text(
        todo.title,
        style: TextStyle(
          decoration: todo.isCompleted ? TextDecoration.lineThrough : null,
          color: todo.isCompleted ? AppColors.textMuted : AppColors.textPrimary,
          fontWeight: todo.isCompleted ? FontWeight.normal : FontWeight.w600,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (todo.notes != null && todo.notes!.isNotEmpty)
            Text(
              todo.notes!,
              style: TextStyle(
                fontSize: 12,
                color: todo.isCompleted ? AppColors.textMuted : AppColors.textSecondary,
                decoration: todo.isCompleted ? TextDecoration.lineThrough : null,
              ),
            ),
          const SizedBox(height: 2),
          Text(
            '來自：${event.title}',
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
        ],
      ),
      trailing: assignee != null
          ? CircleAvatar(
              radius: 12,
              backgroundImage: NetworkImage(assignee.avatarUrl ?? 'https://ui-avatars.com/api/?name=${assignee.name}'),
            )
          : null,
      onTap: () {
        final state = context.findAncestorStateOfType<_ItineraryScreenState>();
        state?._showEventForm(context, existing: event, presetDayId: dayId, presetDate: event.startTime);
      },
    );
  }
}

// ── 事件 Tile ───────────────────────────────────────────────────
class _EventTile extends ConsumerWidget {
  final TravelEvent event;
  final String dayId;
  final List<User> users;

  const _EventTile({super.key, required this.event, required this.dayId, required this.users});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final start = DateFormat('HH:mm').format(event.startTime);
    final end = DateFormat('HH:mm').format(event.endTime);
    final hasMap = event.googleMapUrl != null && event.googleMapUrl!.isNotEmpty;

    // Check completion status for indicators
    final totalTodos = event.todos.length;
    final completedTodos = event.todos.where((t) => t.isCompleted).length;
    final allDone = totalTodos > 0 && completedTodos == totalTodos;
    final anyTodo = totalTodos > 0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!event.isAnytime)
            Column(
              children: [
                Container(
                  width: 48,
                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      Text(start, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.primary)),
                      const SizedBox(height: 2),
                      Text(end, style: TextStyle(fontSize: 10, color: AppColors.primary.withOpacity(0.6), fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                if (anyTodo) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    decoration: BoxDecoration(
                      color: allDone ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '待辦事項',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: allDone ? Colors.green : Colors.red,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          if (event.isAnytime)
            const SizedBox(width: 8),

          const SizedBox(width: 12),

          Expanded(
            child: InkWell(
              onTap: () {
                final state = context.findAncestorStateOfType<_ItineraryScreenState>();
                state?._showEventForm(context, existing: event, presetDayId: dayId, presetDate: event.startTime);
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.surfaceCard.withOpacity(0.5)),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4, offset: const Offset(0, 2)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(event.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary))),
                        if (hasMap)
                          Icon(Icons.map_outlined, size: 16, color: AppColors.primary.withOpacity(0.7)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.location_on_rounded, size: 14, color: AppColors.primary.withOpacity(0.6)),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            event.location,
                            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, overflow: TextOverflow.ellipsis),
                          ),
                        ),
                      ],
                    ),
                    if (event.notes != null && event.notes!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        '💬 ${event.notes!}',
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── EventForm BottomSheet ─────────────────────────────────────────
class _EventFormSheet extends ConsumerStatefulWidget {
  final String? presetDayId;
  final DateTime? presetDate;
  final TravelEvent? existing;
  final TimeOfDay? defaultStartTime;
  final void Function(TravelEvent, DateTime, String?) onSave;
  final VoidCallback? onDelete;
  final dynamic currentUser;
  final List<User> users;

  const _EventFormSheet({
    this.presetDayId,
    this.presetDate,
    this.existing,
    required this.onSave,
    this.onDelete,
    this.defaultStartTime,
    this.currentUser,
    required this.users,
  });

  @override
  ConsumerState<_EventFormSheet> createState() => _EventFormSheetState();
}

class _EventFormSheetState extends ConsumerState<_EventFormSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _mapCtrl;
  double? _selectedLat;
  double? _selectedLng;
  String? _selectedPlaceId;
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;
  late DateTime _selectedDate;
  bool _titleError = false;
  bool _isAnytime = false;
  bool _isSearching = false;
  List<ItineraryTodo> _todos = [];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _locationCtrl = TextEditingController(text: e?.location ?? '');
    _descCtrl = TextEditingController(text: e?.notes ?? '');
    _mapCtrl = TextEditingController(text: e?.googleMapUrl ?? '');
    _selectedLat = e?.lat;
    _selectedLng = e?.lng;
    _selectedPlaceId = e?.placeId;

    _startTime = e != null
        ? TimeOfDay.fromDateTime(e.startTime)
        : (widget.defaultStartTime ?? const TimeOfDay(hour: 9, minute: 0));
    _endTime = e != null
        ? TimeOfDay.fromDateTime(e.endTime)
        : TimeOfDay.fromDateTime((widget.defaultStartTime != null 
            ? DateTime(2000, 1, 1, widget.defaultStartTime!.hour, widget.defaultStartTime!.minute).add(const Duration(hours: 2)) 
            : DateTime(2000, 1, 1, 9, 0).add(const Duration(hours: 2))));
    _selectedDate = e != null
        ? DateTime(e.startTime.year, e.startTime.month, e.startTime.day)
        : (widget.presetDate != null
            ? DateTime(widget.presetDate!.year, widget.presetDate!.month,
                widget.presetDate!.day)
            : DateTime.now());
    _isAnytime = e?.isAnytime ?? false;
    _todos = e?.todos.toList() ?? [];
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (_, scroll) => Container(
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  Text(isEdit ? '編輯行程' : '新增行程',
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary)),
                  const Spacer(),
                  TextButton(
                    onPressed: _save,
                    child: const Text('儲存',
                        style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: scroll,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _field('標題', _titleCtrl, hint: '例：早餐', isRequired: true),
                    const SizedBox(height: 14),
                    GestureDetector(
                      onTap: () async {
                        final repo = ref.read(placesRepositoryProvider);
                        final p = await showSearch<PlaceSearchResult?>(
                          context: context,
                          delegate: GooglePlacesSearchDelegate(repository: repo),
                        );
                        if (p != null) {
                          setState(() {
                            _locationCtrl.text = p.description;
                            _isSearching = true;
                          });
                          try {
                            final details = await repo.getPlaceDetails(p.placeId);
                            setState(() {
                              _selectedPlaceId = details.placeId;
                              _selectedLat = details.lat;
                              _selectedLng = details.lng;
                              _mapCtrl.text = 'https://www.google.com/maps/search/?api=1&query=${details.lat},${details.lng}';
                            });
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('獲取地點詳情失敗: $e')),
                              );
                            }
                            debugPrint("Places details fetch error: $e");
                          } finally {
                            if (mounted) setState(() => _isSearching = false);
                          }
                        }
                      },
                      child: AbsorbPointer(child: _field('點擊搜尋地點...', _locationCtrl)),
                    ),
                    const SizedBox(height: 14),
                    _field('備註', _descCtrl, hint: '例：請著正裝入場', maxLines: 3),
                    const SizedBox(height: 14),
                    _field('Google Map 連結', _mapCtrl, hint: 'https://maps.google.com/?q=...'),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('無時間行程 (Anytime)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                            Text('加入到當日隨時可去清單中', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                          ],
                        ),
                        Switch(
                          value: _isAnytime,
                          activeColor: AppColors.primary,
                          onChanged: (val) => setState(() => _isAnytime = val),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _datePicker(),
                    const SizedBox(height: 14),
                    if (!_isAnytime)
                      Row(
                        children: [
                          Expanded(child: _timePicker('開始時間', _startTime, (t) => setState(() => _startTime = t))),
                          const SizedBox(width: 12),
                          Expanded(child: _timePicker('結束時間', _endTime, (t) => setState(() => _endTime = t))),
                        ],
                      ),

                    const SizedBox(height: 24),
                    const Text('待辦事項', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                    const SizedBox(height: 12),
                    ...List.generate(_todos.length, (i) {
                      final todo = _todos[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.divider.withOpacity(0.5)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    decoration: const InputDecoration(hintText: '事項標題', border: InputBorder.none, isDense: true),
                                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                                    onChanged: (val) {
                                      _todos[i] = todo.copyWith(title: val);
                                    },
                                    controller: TextEditingController.fromValue(
                                      TextEditingValue(
                                        text: todo.title,
                                        selection: TextSelection.collapsed(offset: todo.title.length),
                                      ),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline, color: Colors.red, size: 20),
                                  onPressed: () => setState(() => _todos.removeAt(i)),
                                ),
                              ],
                            ),
                            TextField(
                              decoration: const InputDecoration(
                                hintText: '補充詳細資訊...',
                                border: InputBorder.none,
                                isDense: true,
                              ),
                              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                              onChanged: (val) {
                                _todos[i] = todo.copyWith(notes: val);
                              },
                              controller: TextEditingController.fromValue(
                                TextEditingValue(
                                  text: todo.notes ?? '',
                                  selection: TextSelection.collapsed(offset: (todo.notes ?? '').length),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text('負責人', style: TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: widget.users.map((u) {
                                  final sel = todo.assigneeId == u.id;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 6),
                                    child: GestureDetector(
                                      onTap: () => setState(() => _todos[i] = todo.copyWith(assigneeId: sel ? null : u.id)),
                                      child: CircleAvatar(
                                        radius: 14,
                                        backgroundColor: sel ? AppColors.secondary : AppColors.divider.withOpacity(0.3),
                                        child: CircleAvatar(
                                          radius: 12,
                                          backgroundImage: NetworkImage(u.avatarUrl ?? 'https://ui-avatars.com/api/?name=${u.name}'),
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    TextButton.icon(
                      onPressed: () => setState(() => _todos.add(ItineraryTodo(id: 'todo_${DateTime.now().millisecondsSinceEpoch}', title: ''))),
                      icon: const Icon(Icons.add_circle_outline, size: 20, color: AppColors.primary),
                      label: const Text('新增事項', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                    ),

                    if (widget.existing != null) ...[
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => _confirmDelete(context),
                          icon: const Icon(Icons.delete_rounded, color: AppColors.accent),
                          label: const Text('刪除此行程', style: TextStyle(color: AppColors.accent)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.accent),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, {String? hint, int maxLines = 1, bool isRequired = false}) {
    final showError = isRequired && _titleError;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          maxLines: maxLines,
          onChanged: isRequired ? (_) => setState(() => _titleError = false) : null,
          decoration: InputDecoration(
            hintText: showError ? '請輸入標題！' : hint,
            hintStyle: showError ? const TextStyle(color: Colors.red) : null,
            enabledBorder: showError ? OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Colors.red, width: 1.5)) : null,
            focusedBorder: showError ? OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Colors.red, width: 2)) : null,
          ),
        ),
      ],
    );
  }

  Widget _datePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('日期', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: () async {
            final picked = await showDatePicker(context: context, initialDate: _selectedDate, firstDate: DateTime(2020), lastDate: DateTime(2030));
            if (picked != null) setState(() => _selectedDate = picked);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(color: AppColors.surfaceCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.divider, width: 1.5)),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_rounded, size: 16, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(DateFormat('yyyy/MM/dd (E)', 'zh_TW').format(_selectedDate), style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _timePicker(String label, TimeOfDay time, void Function(TimeOfDay) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: () async {
            final picked = await showTimePicker(context: context, initialTime: time);
            if (picked != null) onChanged(picked);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(color: AppColors.surfaceCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.divider, width: 1.5)),
            child: Row(
              children: [
                const Icon(Icons.access_time_rounded, size: 16, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(time.format(context), style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('確認刪除'),
        content: const Text('確定要刪除這筆行程嗎？'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          TextButton(onPressed: () {Navigator.pop(ctx); Navigator.pop(context); widget.onDelete!();}, child: const Text('刪除', style: TextStyle(color: AppColors.accent))),
        ],
      ),
    );
  }

  void _save() {
    if (_titleCtrl.text.trim().isEmpty) {setState(() => _titleError = true); return;}
    final base = _selectedDate;
    final start = DateTime(base.year, base.month, base.day, _startTime.hour, _startTime.minute);
    final end = DateTime(base.year, base.month, base.day, _endTime.hour, _endTime.minute);

    final event = TravelEvent(
      id: widget.existing?.id ?? 'evt_${DateTime.now().millisecondsSinceEpoch}',
      title: _titleCtrl.text.trim(),
      location: _locationCtrl.text.trim(),
      googleMapUrl: _mapCtrl.text.trim().isEmpty ? null : _mapCtrl.text.trim(),
      notes: _descCtrl.text.trim(),
      startTime: start,
      endTime: end,
      isAnytime: _isAnytime,
      placeId: _selectedPlaceId,
      lat: _selectedLat,
      lng: _selectedLng,
      orderIndex: widget.existing?.orderIndex ?? 0,
      lastEditedBy: widget.currentUser?.id,
      lastEditedAt: DateTime.now(),
      todos: _todos,
    );
    widget.onSave(event, _selectedDate, widget.existing != null ? (widget.presetDayId ?? 'temp') : null);
    Navigator.pop(context);
  }
}

// ── Add To-do BottomSheet (Quick Entry) ──────────────────────────────
class _AddTodoSheet extends StatefulWidget {
  final List<User> users;
  final List<DailyVm> itineraries;
  final Function(ItineraryTodo todo, String eventId, String dayId) onSave;

  const _AddTodoSheet({required this.users, required this.itineraries, required this.onSave, Key? key}) : super(key: key);

  @override
  State<_AddTodoSheet> createState() => _AddTodoSheetState();
}

class _AddTodoSheetState extends State<_AddTodoSheet> {
  final _titleCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String? _selectedEventId;
  String? _selectedDayId;
  String? _selectedAssigneeId;

  @override
  Widget build(BuildContext context) {
    final allEvents = <Map<String, dynamic>>[];
    for (final day in widget.itineraries) {
      for (final event in day.events) {
        allEvents.add({'id': event.id, 'title': event.title, 'dayId': day.id});
      }
    }

    return Container(
      padding: EdgeInsets.only(top: 20, left: 20, right: 20, bottom: MediaQuery.of(context).viewInsets.bottom + 40),
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('新增待辦事項', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                const Spacer(),
                TextButton(onPressed: _save, child: const Text('新增', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700))),
              ],
            ),
            const Divider(),
            const SizedBox(height: 16),
            const Text('關聯行程', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedEventId,
              decoration: const InputDecoration(hintText: '選擇關聯的行程...'),
              items: allEvents.map((e) => DropdownMenuItem(value: e['id'] as String, child: Text(e['title'] as String, style: const TextStyle(fontSize: 14)))).toList(),
              onChanged: (val) {
                final match = allEvents.firstWhere((e) => e['id'] == val);
                setState(() {_selectedEventId = val; _selectedDayId = match['dayId'];});
              },
            ),
            const SizedBox(height: 16),
            const Text('事項標題', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            TextField(controller: _titleCtrl, decoration: const InputDecoration(hintText: '例如：購買儲值卡')),
            const SizedBox(height: 16),
            const Text('詳細說明', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            TextField(controller: _notesCtrl, decoration: const InputDecoration(hintText: '補充詳細資訊...'), maxLines: 3),
            const SizedBox(height: 16),
            const Text('負責人', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: widget.users.map((u) {
                final sel = _selectedAssigneeId == u.id;
                return ChoiceChip(label: Text(u.name), selected: sel, onSelected: (_) => setState(() => _selectedAssigneeId = sel ? null : u.id));
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  void _save() {
    if (_titleCtrl.text.isEmpty || _selectedEventId == null) return;
    final todo = ItineraryTodo(
      id: 'todo_${DateTime.now().millisecondsSinceEpoch}',
      title: _titleCtrl.text.trim(),
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      assigneeId: _selectedAssigneeId,
      isCompleted: false,
    );
    widget.onSave(todo, _selectedEventId!, _selectedDayId!);
    Navigator.pop(context);
  }
}
