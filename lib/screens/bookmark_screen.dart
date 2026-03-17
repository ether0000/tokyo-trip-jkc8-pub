import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import '../providers/bookmark_provider.dart';
import '../models/bookmark_model.dart';
import '../providers/auth_provider.dart';
import '../repositories/mock_repository.dart';
import '../models/user_model.dart';
import '../providers/user_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/places_helper.dart';
import '../providers/places_provider.dart';

class BookmarkScreen extends ConsumerStatefulWidget {
  const BookmarkScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<BookmarkScreen> createState() => _BookmarkScreenState();
}

class _BookmarkScreenState extends ConsumerState<BookmarkScreen> {
  String? _filterCreatorId;
  String? _filterCategory;

  @override
  Widget build(BuildContext context) {
    final bookmarksAsync = ref.watch(bookmarkProvider);
    final usersAsync = ref.watch(allUsersProvider);
    final users = usersAsync.value ?? [];

    return Scaffold(
      body: bookmarksAsync.when(
        data: (all) {
          // Collect unique categories for sub-filter
          final categories =
              all
                  .map((b) => b.category)
                  .toSet()
                  .where((c) => c.isNotEmpty)
                  .toList()
                ..sort();

          var shown = all;
          if (_filterCreatorId != null) {
            shown = shown
                .where((b) => b.createdById == _filterCreatorId)
                .toList();
          }
          if (_filterCategory != null) {
            shown = shown.where((b) => b.category == _filterCategory).toList();
          }

          return Column(
            children: [
              // ── Creator filter bar ──
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  children: [
                    _FilterChip(
                      label: '所有成員',
                      selected: _filterCreatorId == null,
                      onTap: () => setState(() => _filterCreatorId = null),
                    ),
                    ...users.map(
                      (u) => _FilterChip(
                        label: u.name,
                        selected: _filterCreatorId == u.id,
                        onTap: () => setState(() => _filterCreatorId = u.id),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Category filter bar ──
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  children: [
                    _FilterChip(
                      label: '全部分類',
                      selected: _filterCategory == null,
                      onTap: () => setState(() => _filterCategory = null),
                    ),
                    ...categories.map(
                      (c) => _FilterChip(
                        label: c,
                        selected: _filterCategory == c,
                        onTap: () => setState(() => _filterCategory = c),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: shown.isEmpty
                    ? const Center(
                        child: Text(
                          '尚無收藏，點 + 新增',
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 80),
                        itemCount: shown.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (ctx, i) {
                          final bm = shown[i];
                          final currentUser = ref.watch(authProvider);
                          var creator = users.isEmpty
                              ? User(id: bm.createdById, name: '載入中...')
                              : users.firstWhere(
                                  (u) => u.id == bm.createdById,
                                  orElse: () => users.first,
                                );
                          if (currentUser != null &&
                              currentUser.id == creator.id) {
                            creator = currentUser;
                          }
                          return _BookmarkTile(
                            bm: bm,
                            creator: creator,
                            onEdit: () => _showForm(context, existing: bm),
                          );
                        },
                      ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'bookmark_fab',
        onPressed: () => _showForm(context),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }

  void _showForm(BuildContext context, {Bookmark? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _BookmarkFormSheet(
        existing: existing,
        onSave: (bm) {
          if (existing == null) {
            ref.read(bookmarkProvider.notifier).add(bm);
          } else {
            ref.read(bookmarkProvider.notifier).updateItem(bm);
          }
        },
        onDelete: existing != null
            ? () => ref.read(bookmarkProvider.notifier).remove(existing.id)
            : null,
        currentUserId: ref.read(authProvider)?.id ?? 'Jenny',
      ),
    );
  }
}

// ── Filter Chip ─────────────────────────────────────────────────
class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.divider,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.surfaceCard : AppColors.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

// ── Bookmark Tile ───────────────────────────────────────────────
class _BookmarkTile extends StatelessWidget {
  final Bookmark bm;
  final dynamic creator;
  final VoidCallback onEdit;

  const _BookmarkTile({
    required this.bm,
    required this.creator,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final hasMap = bm.googleMapUrl != null && bm.googleMapUrl!.isNotEmpty;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: AppColors.primary,
          backgroundImage:
              (creator.avatarUrl != null &&
                  creator.avatarUrl!.startsWith('http'))
              ? NetworkImage(creator.avatarUrl!)
              : null,
          child:
              (creator.avatarUrl == null ||
                  !creator.avatarUrl!.startsWith('http'))
              ? Text(
                  creator.name.substring(0, 1),
                  style: const TextStyle(
                    color: AppColors.surfaceCard,
                    fontWeight: FontWeight.w700,
                  ),
                )
              : null,
        ),
        title: Text(
          bm.name,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (bm.location != null && bm.location!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Row(
                  children: [
                    const Icon(Icons.location_on_rounded, size: 14, color: AppColors.primary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        bm.location!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 2),
            Row(
              children: [
                Text(
                  bm.category,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                  ),
                ),
                if (bm.note != null && bm.note!.isNotEmpty) ...[
                  const Text(
                    ' • ',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                  Expanded(
                    child: Text(
                      '💬 ${bm.note}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasMap)
              IconButton(
                icon: const Icon(
                  Icons.map_outlined,
                  color: AppColors.primary,
                  size: 20,
                ),
                onPressed: () async {
                  final url = Uri.parse(bm.googleMapUrl!);
                  if (await canLaunchUrl(url)) {
                    await launchUrl(url, mode: LaunchMode.externalApplication);
                  } else {
                    if (context.mounted) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(const SnackBar(content: Text('無法開啟地圖連結')));
                    }
                  }
                },
              ),
            IconButton(
              icon: const Icon(
                Icons.edit_rounded,
                color: AppColors.textMuted,
                size: 18,
              ),
              onPressed: onEdit,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Bookmark Form Sheet ──────────────────────────────────────────
class _BookmarkFormSheet extends ConsumerStatefulWidget {
  final Bookmark? existing;
  final void Function(Bookmark) onSave;
  final VoidCallback? onDelete;
  final String currentUserId;

  const _BookmarkFormSheet({
    this.existing,
    required this.onSave,
    this.onDelete,
    required this.currentUserId,
  });

  @override
  ConsumerState<_BookmarkFormSheet> createState() => _BookmarkFormSheetState();
}

class _BookmarkFormSheetState extends ConsumerState<_BookmarkFormSheet> {
  late final TextEditingController _nameCtrl; // 標題
  late final TextEditingController _locationCtrl; // 地址
  late final TextEditingController _mapCtrl;
  late final TextEditingController _noteCtrl;
  late final TextEditingController _customCatCtrl;
  String? _selectedPlaceId;

  // Task 3.2: preset categories + custom
  static const _presets = [
    '自訂 (Custom)',
    '餐廳 (Restaurant)',
    '咖啡廳 (Cafe)',
    '甜點 (Dessert)',
    '購物 (Shopping)',
    '景點 (Attraction)',
    '藥妝 (Pharmacy)',
    '百貨 (Department Store)',
  ];
  late String _selectedCategory; // holds preset or '自訂…'
  bool _nameError = false;

  String get _finalCategory => _selectedCategory == '自訂 (Custom)'
      ? _customCatCtrl.text.trim()
      : _selectedCategory;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _locationCtrl = TextEditingController(text: e?.location ?? '');
    _mapCtrl = TextEditingController(text: e?.googleMapUrl ?? '');
    _noteCtrl = TextEditingController(text: e?.note ?? '');
    final existingCat = e?.category ?? '';
    _selectedCategory = _presets.contains(existingCat)
        ? existingCat
        : (existingCat.isEmpty ? '自訂 (Custom)' : '自訂 (Custom)');
    _customCatCtrl = TextEditingController(
      text: _presets.contains(existingCat) ? '' : existingCat,
    );
    _selectedPlaceId = e?.googlePlaceId;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  widget.existing == null ? '新增口袋店家' : '編輯口袋店家',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                TextButton(onPressed: _save, child: const Text('儲存')),
              ],
            ),
            const SizedBox(height: 12),
            _field('標題 *', _nameCtrl, hint: '例如：店家名稱或地標', isRequired: true),
            const SizedBox(height: 12),
            const Text(
              '搜尋地址 (自動帶入連結)',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 6),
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
                    if (_nameCtrl.text.isEmpty) {
                      _nameCtrl.text = p.description.split(',').first;
                    }
                    _selectedPlaceId = p.placeId;
                  });

                  try {
                    final details = await repo.getPlaceDetails(p.placeId);
                    _mapCtrl.text = 'https://www.google.com/maps/search/?api=1&query=${details.lat},${details.lng}';
                  } catch (e) {
                    debugPrint("Places details fetch error: $e");
                  }
                }
              },
              child: AbsorbPointer(
                child: TextField(
                  controller: _locationCtrl,
                  decoration: const InputDecoration(
                    hintText: '點擊搜尋地址...',
                    prefixIcon: Icon(
                      Icons.location_on,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _field('Google Map 連結 (搜尋後自動填寫)', _mapCtrl, hint: '搜尋地點後會自動填寫'),
            const SizedBox(height: 12),
            // Task 3.2: category dropdown
            const Text(
              '分類',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              items: _presets
                  .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedCategory = v ?? '自訂 (Custom)'),
            ),
            if (_selectedCategory == '自訂 (Custom)') ...[
              const SizedBox(height: 8),
              TextField(
                controller: _customCatCtrl,
                decoration: const InputDecoration(
                  hintText: '請輸入自訂分類…',
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                ),
              ),
            ],
            _field('備註', _noteCtrl, hint: '例：要提前訂位', maxLines: 2),
            const SizedBox(height: 16),
            // ── Delete (edit only, Task 3.1) ──
            if (widget.onDelete != null) ...[
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _confirmDelete(context),
                  icon: const Icon(
                    Icons.delete_rounded,
                    color: AppColors.accent,
                  ),
                  label: const Text(
                    '刪除此店家',
                    style: TextStyle(color: AppColors.accent),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.accent),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController ctrl, {
    String? hint,
    int maxLines = 1,
    bool isRequired = false,
  }) {
    final showError = isRequired && _nameError;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          maxLines: maxLines,
          onChanged: isRequired
              ? (_) {
                  if (_nameError && ctrl.text.trim().isNotEmpty) {
                    setState(() => _nameError = false);
                  }
                }
              : null,
          style: showError ? const TextStyle(color: Colors.red) : null,
          decoration: InputDecoration(
            hintText: showError ? '請輸入店家名稱！' : hint,
            hintStyle: showError ? const TextStyle(color: Colors.red) : null,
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

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('確認刪除'),
        content: const Text('確定要刪除這家店家嗎？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
              widget.onDelete!();
            },
            child: const Text('刪除', style: TextStyle(color: AppColors.accent)),
          ),
        ],
      ),
    );
  }

  void _save() {
    if (_nameCtrl.text.trim().isEmpty) {
      setState(() => _nameError = true);
      return;
    }
    widget.onSave(
      Bookmark(
        id:
            widget.existing?.id ??
            'bm_${DateTime.now().millisecondsSinceEpoch}',
        tripId: 'trip-001',
        name: _nameCtrl.text.trim(),
        category: _finalCategory.isEmpty ? '其他' : _finalCategory,
        location: _locationCtrl.text.trim().isEmpty
            ? null
            : _locationCtrl.text.trim(),
        googleMapUrl: _mapCtrl.text.trim().isEmpty
            ? null
            : _mapCtrl.text.trim(),
        googlePlaceId: _selectedPlaceId,
        note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
        createdById: widget.existing?.createdById ?? widget.currentUserId,
      ),
    );
    Navigator.pop(context);
  }
}
