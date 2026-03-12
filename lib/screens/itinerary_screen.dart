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
import 'package:tokyo_trip_planner/utils/places_helper.dart';

class ItineraryScreen extends ConsumerWidget {
  const ItineraryScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final daysAsync = ref.watch(dailyItineraryProvider);
    final usersAsync = ref.watch(allUsersProvider);
    final users = usersAsync.value ?? [];

    return Scaffold(
      body: daysAsync.when(
        data: (allDays) {
          final days = allDays.where((d) => d.events.isNotEmpty).toList();
          if (days.isEmpty) {
            return const Center(child: Text('尚無行程，點 + 新增', style: TextStyle(color: AppColors.textMuted)));
          }
          return ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 80),
            itemCount: days.length,
            itemBuilder: (context, index) {
              final daily = days[index];
              final dateStr = DateFormat('MM/dd (E)', 'zh_TW').format(daily.date);
              final title = 'Day ${daily.dayNumber}  ·  $dateStr';
              final events = daily.events.toList();
              final timedEvents = events.where((e) => !e.isAnytime).toList()
                ..sort((a, b) => a.startTime.compareTo(b.startTime));
              final anytimeEvents = events.where((e) => e.isAnytime).toList()
                ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

              return Accordion(
                key: ValueKey(daily.id),
                title: title,
                initiallyExpanded: index == 0,
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (timedEvents.isNotEmpty || anytimeEvents.isEmpty) ...[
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
                      ReorderableListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: anytimeEvents.length,
                        itemBuilder: (context, index) {
                          final e = anytimeEvents[index];
                          return _EventTile(
                            key: ValueKey(e.id), // Key is strictly required for ReorderableListView
                            event: e,
                            dayId: daily.id,
                            users: users,
                          );
                        },
                        onReorder: (oldIndex, newIndex) {
                          if (oldIndex < newIndex) {
                            newIndex -= 1;
                          }
                          final item = anytimeEvents.removeAt(oldIndex);
                          anytimeEvents.insert(newIndex, item);
                          
                          // Update all order indexes
                          final reorderedList = anytimeEvents.asMap().entries.map((entry) {
                            return entry.value.copyWith(orderIndex: entry.key);
                          }).toList();
                          
                          ref.read(dailyItineraryProvider.notifier).updateEventsOrder('trip-001', daily.id, reorderedList);
                        },
                      ),
                    ],
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.add_circle_rounded, color: AppColors.primary, size: 22),
                      onPressed: () => _showEventForm(context, ref, presetDayId: daily.id, presetDate: daily.date),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'itinerary_fab', // Changed to avoid hero conflict
        onPressed: () => _showEventForm(context, ref),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }

  void _showEventForm(
    BuildContext context,
    WidgetRef ref, {
    String? presetDayId,
    DateTime? presetDate,
    TravelEvent? existing,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EventFormSheet(
        presetDayId: presetDayId,
        presetDate: presetDate,
        existing: existing,
        onSave: (event, savedDate, oldDayId) async {
          const tripId = 'trip-001';
          final dailyNotifier = ref.read(dailyItineraryProvider.notifier);

          // 1. Ensure the target day exists
          final day = await dailyNotifier.ensureDay(savedDate, tripId);

          if (existing == null) {
            // New event
            await dailyNotifier.addEvent(tripId, day.id, event);
          } else {
            // Update existing
            if (oldDayId != null && oldDayId != day.id) {
              // Day changed: remove from old, add to new
              await dailyNotifier.deleteEvent(tripId, oldDayId, event.id);
              await dailyNotifier.addEvent(tripId, day.id, event);
            } else {
              // Same day: just update
              await dailyNotifier.updateEvent(tripId, day.id, event);
            }
          }
        },
        currentUser: ref.read(authProvider),
      ),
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

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 時間欄 (只在 Timed 顯示)
          if (!event.isAnytime)
            Container(
              width: 48,
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.divider),
              ),
              child: Text(
                '$start\n$end',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    height: 1.4),
              ),
            ),
          if (!event.isAnytime) const SizedBox(width: 10),
          // 內容欄
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.divider),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: hasMap ? () => _openMap(context) : null,
                          child: Row(
                            children: [
                              if (event.isAnytime) 
                                const Padding(
                                  padding: EdgeInsets.only(right: 6),
                                  child: Icon(Icons.drag_indicator_rounded, size: 16, color: AppColors.textMuted),
                                ),
                              Expanded(
                                child: Text(
                                  event.title,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: hasMap
                                        ? AppColors.primary
                                        : AppColors.textPrimary,
                                    fontSize: 14,
                                    decoration: hasMap
                                        ? TextDecoration.underline
                                        : TextDecoration.none,
                                    decorationColor: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // ── Edit icon (Task 1.1) ──
                      GestureDetector(
                        onTap: () => _openEditSheet(context, ref),
                        child: const Padding(
                          padding: EdgeInsets.only(left: 4),
                          child: Icon(Icons.edit_rounded,
                              color: AppColors.textMuted, size: 16),
                        ),
                      ),
                    ],
                  ),
                  if (event.location.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        '📍 ${event.location}',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ),
                  if (event.notes != null &&
                      event.notes!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        event.notes!,
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.textMuted),
                      ),
                    ),
                  if (event.lastEditedBy != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Row(
                        children: [
                          const Icon(Icons.edit_outlined,
                              size: 10, color: AppColors.textMuted),
                          const SizedBox(width: 4),
                          Text(
                            (() {
                              if (users.isEmpty) return '載入中...';
                              final editor = users.where((u) => u.id == event.lastEditedBy).firstOrNull;
                              final displayName = editor?.name ?? event.lastEditedBy ?? 'Unknown';
                              return '$displayName · ${event.lastEditedAt != null ? DateFormat('MM/dd HH:mm').format(event.lastEditedAt!) : ''}';
                            })(),
                            style: const TextStyle(
                                fontSize: 10, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openMap(BuildContext context) async {
    // 如果我們有實際座標 (lat, lng)，就使用更精準的導航 URI
    if (event.lat != null && event.lng != null) {
      final navUri = Uri.parse('https://www.google.com/maps/search/?api=1&query=${event.lat},${event.lng}');
      if (await canLaunchUrl(navUri)) {
        await launchUrl(navUri, mode: LaunchMode.externalApplication);
        return;
      }
    }

    // Fallback to legacy map URL
    if (event.googleMapUrl != null && event.googleMapUrl!.isNotEmpty) {
      final url = event.googleMapUrl!;
      final uri = Uri.tryParse(url);
      if (uri != null && await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('無法開啟連結：$url')),
          );
        }
      }
    }
  }

  void _openEditSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _EventFormSheet(
        presetDayId: dayId,
        presetDate: event.startTime,
        existing: event,
        onSave: (e, savedDate, oldDayId) async {
          const tripId = 'trip-001';
          final dailyNotifier = ref.read(dailyItineraryProvider.notifier);
          final day = await dailyNotifier.ensureDay(savedDate, tripId);
          
          if (oldDayId != null && oldDayId != day.id) {
            // Day changed
            await dailyNotifier.deleteEvent(tripId, oldDayId, e.id);
            await dailyNotifier.addEvent(tripId, day.id, e);
          } else {
            // Same day
            await dailyNotifier.updateEvent(tripId, day.id, e);
          }
        },
        onDelete: () async {
          const tripId = 'trip-001';
          await ref.read(dailyItineraryProvider.notifier).deleteEvent(tripId, dayId, event.id);
        },
        currentUser: ref.read(authProvider),
      ),
    );
  }
}

// ── EventForm BottomSheet ─────────────────────────────────────────
class _EventFormSheet extends ConsumerStatefulWidget {
  final String? presetDayId;
  final DateTime? presetDate;
  final TravelEvent? existing;
  final void Function(TravelEvent, DateTime, String?) onSave;
  final VoidCallback? onDelete;
  final dynamic currentUser;

  const _EventFormSheet({
    this.presetDayId,
    this.presetDate,
    this.existing,
    required this.onSave,
    this.onDelete,
    this.currentUser,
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
        : const TimeOfDay(hour: 9, minute: 0);
    _endTime = e != null
        ? TimeOfDay.fromDateTime(e.endTime)
        : const TimeOfDay(hour: 11, minute: 0);
    _selectedDate = e != null
        ? DateTime(e.startTime.year, e.startTime.month, e.startTime.day)
        : (widget.presetDate != null
            ? DateTime(widget.presetDate!.year, widget.presetDate!.month,
                widget.presetDate!.day)
            : DateTime.now());
    _isAnytime = e?.isAnytime ?? false;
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
            const Divider(height: 1),
            Expanded(
              child: ListView(
                controller: scroll,
                padding: const EdgeInsets.all(20),
                children: [
                  _field('行程標題 *', _titleCtrl,
                      hint: '例：明治神宮参拝', isRequired: true),
                  const SizedBox(height: 14),
                  
                  // Google Places Autocomplete 
                  const Text('地點名稱搜尋',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary)),
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: () async {
                      // 打開搜尋畫面
                      final p = await showSearch<PlaceSearchResult?>(
                        context: context,
                        delegate: GooglePlacesSearchDelegate(),
                      );
                      
                      if (p != null) {
                        setState(() {
                          _locationCtrl.text = p.description;
                        });
                        
                        // 取得詳細資訊 (包含經緯度) - using Places API (New)
                        try {
                          final pid = p.placeId;
                          const key = "AIzaSyBB0IjpinF6s2Pe703LumC_EIT5pxV7LPU";
                          final uri = Uri.parse('https://places.googleapis.com/v1/places/$pid');
                          final res = await http.get(
                            uri,
                            headers: {
                              'X-Goog-Api-Key': key,
                              'X-Goog-FieldMask': 'id,displayName,location',
                            }
                          );

                          if (res.statusCode == 200) {
                            final data = jsonDecode(res.body);
                            final loc = data['location'];
                            if (loc != null) {
                              setState(() {
                                _selectedPlaceId = pid;
                                _selectedLat = loc['latitude']?.toDouble();
                                _selectedLng = loc['longitude']?.toDouble();
                              });
                              _mapCtrl.text = 'https://www.google.com/maps/search/?api=1&query=$_selectedLat,$_selectedLng';
                            }
                          } else {
                            debugPrint("Places details error: ${res.body}");
                          }
                        } catch (e) {
                          debugPrint("Places details fetch error: $e");
                        }
                      }
                    },
                    child: AbsorbPointer(
                      child: _field('點擊搜尋地點...', _locationCtrl),
                    ),
                  ),

                  const SizedBox(height: 14),
                  _field('備註', _descCtrl, hint: '例：請著正裝入場', maxLines: 3),
                  const SizedBox(height: 14),
                  _field('Google Map 連結', _mapCtrl,
                      hint: 'https://maps.google.com/?q=...'),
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
                        onChanged: (val) {
                          setState(() => _isAnytime = val);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // 日期選擇
                  _datePicker(),
                  const SizedBox(height: 14),
                  // 時間選擇
                  if (!_isAnytime)
                    Row(
                      children: [
                        Expanded(
                            child: _timePicker('開始時間', _startTime, (t) {
                          setState(() => _startTime = t);
                        })),
                        const SizedBox(width: 12),
                        Expanded(
                            child: _timePicker('結束時間', _endTime, (t) {
                          setState(() => _endTime = t);
                        })),
                      ],
                    ),
                  // ── Delete button (edit mode only, Task 1.1) ──
                  if (widget.onDelete != null) ...[
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _confirmDelete(context),
                        icon: const Icon(Icons.delete_rounded,
                            color: AppColors.accent),
                        label: const Text('刪除此行程',
                            style: TextStyle(color: AppColors.accent)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.accent),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(50)),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl,
      {String? hint, int maxLines = 1, bool isRequired = false}) {
    final showError = isRequired && _titleError;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary)),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          maxLines: maxLines,
          onChanged: isRequired
              ? (_) {
                  if (_titleError && ctrl.text.trim().isNotEmpty) {
                    setState(() => _titleError = false);
                  }
                }
              : null,
          style: showError
              ? const TextStyle(color: Colors.red)
              : null,
          decoration: InputDecoration(
            hintText: showError ? '請輸入標題！' : hint,
            hintStyle: showError
                ? const TextStyle(color: Colors.red)
                : null,
            enabledBorder: showError
                ? OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Colors.red, width: 1.5),
                  )
                : null,
            focusedBorder: showError
                ? OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Colors.red, width: 2),
                  )
                : null,
          ),
        ),
      ],
    );
  }

  Widget _datePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('日期',
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary)),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: _selectedDate,
              firstDate: DateTime(2020),
              lastDate: DateTime(2030),
            );
            if (picked != null) setState(() => _selectedDate = picked);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.divider, width: 1.5),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_rounded,
                    size: 16, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  DateFormat('yyyy/MM/dd (E)', 'zh_TW').format(_selectedDate),
                  style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary),
                ),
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
        Text(label,
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary)),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: () async {
            final picked = await showTimePicker(context: context, initialTime: time);
            if (picked != null) onChanged(picked);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.divider, width: 1.5),
            ),
            child: Row(
              children: [
                const Icon(Icons.access_time_rounded,
                    size: 16, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(time.format(context),
                    style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary)),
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
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);   // close dialog
              Navigator.pop(context); // close edit sheet
              widget.onDelete!();
            },
            child: const Text('刪除',
                style: TextStyle(color: AppColors.accent)),
          ),
        ],
      ),
    );
  }

  void _save() {
    if (_titleCtrl.text.trim().isEmpty) {
      setState(() => _titleError = true);
      return;
    }
    final base = _selectedDate;
    final start = DateTime(base.year, base.month, base.day,
        _startTime.hour, _startTime.minute);
    final end = DateTime(base.year, base.month, base.day,
        _endTime.hour, _endTime.minute);

    final event = TravelEvent(
      id: widget.existing?.id ??
          'evt_${DateTime.now().millisecondsSinceEpoch}',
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
    );
    
    // Check for conflicts if it's a timed event
    if (!_isAnytime) {
      final daysAsync = ref.read(dailyItineraryProvider);
      final days = daysAsync.value ?? [];
      final targetDay = days.where((d) => 
          d.date.year == base.year &&
          d.date.month == base.month &&
          d.date.day == base.day).firstOrNull;

      if (targetDay != null) {
        final hasConflict = targetDay.events.any((e) {
          if (e.isAnytime || e.id == event.id) return false;
          // overlaps if new_start < exist_end && new_end > exist_start
          return event.startTime.isBefore(e.endTime) && event.endTime.isAfter(e.startTime);
        });

        if (hasConflict) {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('⚠ 行程時間重疊', style: TextStyle(fontWeight: FontWeight.w700)),
              content: const Text('新增的行程時間與此日既存的行程有衝突，仍然要新增嗎？'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('取消'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    widget.onSave(event, _selectedDate, widget.existing != null ? (widget.presetDayId ?? 'temp') : null);
                    Navigator.pop(context);
                  },
                  child: const Text('仍然新增', style: TextStyle(color: AppColors.primary)),
                ),
              ],
            ),
          );
          return;
        }
      }
    }

    // Pass _selectedDate so caller can ensureDay()
    widget.onSave(event, _selectedDate, widget.existing != null ? (widget.presetDayId ?? 'temp') : null);
    
    Navigator.pop(context);
  }
}
