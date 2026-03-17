import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import '../providers/checklist_provider.dart';
import '../models/checklist_model.dart';
import '../providers/auth_provider.dart';
import '../repositories/mock_repository.dart';
import '../models/user_model.dart';
import '../providers/user_provider.dart';

class ChecklistScreen extends ConsumerWidget {
  const ChecklistScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const SizedBox.shrink(),
          toolbarHeight: 0,
          bottom: const TabBar(
            labelColor: AppColors.secondaryLight,
            unselectedLabelColor: AppColors.surfaceCard,
            indicatorColor: AppColors.secondaryLight,
            indicatorWeight: 3,
            tabs: [
              Tab(text: '我的行李'),
              Tab(text: '共同清單'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _ChecklistTab(type: 'PERSONAL'),
            _ChecklistTab(type: 'GROUP'),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          heroTag: 'checklist_fab',
          onPressed: () => _showAddSheet(context, ref),
          child: const Icon(Icons.add_rounded, size: 28),
        ),
      ),
    );
  }

  static void _showAddSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ChecklistFormSheet(
        users: ref.read(allUsersProvider).value ?? [],
        onSave: (item) => ref.read(checklistProvider.notifier).add(item),
        currentUserId: ref.read(authProvider)?.id ?? 'Jenny',
      ),
    );
  }
}

// ── Tab 內容 ────────────────────────────────────────────────────
class _ChecklistTab extends ConsumerStatefulWidget {
  final String type;
  const _ChecklistTab({required this.type});

  @override
  ConsumerState<_ChecklistTab> createState() => _ChecklistTabState();
}

class _ChecklistTabState extends ConsumerState<_ChecklistTab> {
  String? _filterAssigneeId;
  String? _filterCategory;

  @override
  Widget build(BuildContext context) {
    final checklistAsync = ref.watch(checklistProvider);
    final usersAsync = ref.watch(allUsersProvider);
    final users = usersAsync.value ?? [];

    return checklistAsync.when(
      data: (all) {
        final currentUser = ref.watch(authProvider);
        final items = all.where((c) {
          if (c.type != widget.type) return false;
          if (widget.type == 'PERSONAL') {
            return c.ownerId == currentUser?.id;
          }
          return true;
        }).toList();

        // Collect categories for sub-filter
        final categories =
            items
                .where((c) => c.category != null && c.category!.isNotEmpty)
                .map((c) => c.category!)
                .toSet()
                .toList()
              ..sort();

        var shown = items;
        if (_filterAssigneeId != null) {
          shown = shown
              .where((c) => c.assigneeId == _filterAssigneeId)
              .toList();
        }
        if (_filterCategory != null) {
          shown = shown.where((c) => c.category == _filterCategory).toList();
        }

        return Column(
          children: [
            if (widget.type == 'GROUP')
              // ── Assignee filter bar ──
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
                      label: '所有負責人',
                      selected: _filterAssigneeId == null,
                      onTap: () => setState(() => _filterAssigneeId = null),
                    ),
                    ...users.map(
                      (u) => _FilterChip(
                        label: u.name,
                        selected: _filterAssigneeId == u.id,
                        onTap: () => setState(() => _filterAssigneeId = u.id),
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
                        '尚無項目，點 + 新增',
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(8, 8, 8, 88),
                      itemCount: shown.length,
                      itemBuilder: (ctx, i) {
                        final item = shown[i];
                        final currentUser = ref.watch(authProvider);
                        var assignee = item.assigneeId != null
                            ? (users.isEmpty
                                  ? User(id: item.assigneeId!, name: '載入中...')
                                  : users.firstWhere(
                                      (u) => u.id == item.assigneeId,
                                      orElse: () => users.first,
                                    ))
                            : null;
                        if (assignee != null &&
                            currentUser != null &&
                            currentUser.id == assignee.id) {
                          assignee = currentUser;
                        }

                        return Card(
                          child: ListTile(
                            leading: Checkbox(
                              value: item.isCompleted,
                              activeColor: AppColors.primary,
                              checkColor: AppColors.surfaceCard,
                              onChanged: (_) => ref
                                  .read(checklistProvider.notifier)
                                  .toggle(item.id),
                            ),
                            title: Text(
                              item.title,
                              style: TextStyle(
                                decoration: item.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: item.isCompleted
                                    ? AppColors.textMuted
                                    : AppColors.textPrimary,
                                fontWeight: item.isCompleted
                                    ? FontWeight.normal
                                    : FontWeight.w600,
                              ),
                            ),
                            subtitle: item.category != null
                                ? Text(
                                    item.category!,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textMuted,
                                    ),
                                  )
                                : null,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (assignee != null) ...[
                                  CircleAvatar(
                                    radius: 14,
                                    backgroundColor: AppColors.primaryLight,
                                    backgroundImage:
                                        (assignee.avatarUrl != null &&
                                            assignee.avatarUrl!.startsWith(
                                              'http',
                                            ))
                                        ? NetworkImage(assignee.avatarUrl!)
                                        : null,
                                    child:
                                        (assignee.avatarUrl == null ||
                                            !assignee.avatarUrl!.startsWith(
                                              'http',
                                            ))
                                        ? Text(
                                            assignee.name.substring(0, 1),
                                            style: const TextStyle(
                                              color: AppColors.surfaceCard,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit_rounded,
                                    color: AppColors.textMuted,
                                    size: 18,
                                  ),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  onPressed: () =>
                                      _showEditSheet(ctx, ref, item, users),
                                ),
                              ],
                            ),
                          ),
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

  void _showEditSheet(
    BuildContext context,
    WidgetRef ref,
    ChecklistItem item,
    List users,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ChecklistFormSheet(
        users: users,
        existing: item,
        onSave: (updated) =>
            ref.read(checklistProvider.notifier).updateItem(updated),
        onDelete: () => ref.read(checklistProvider.notifier).remove(item.id),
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

// ── 新增/編輯 Sheet ─────────────────────────────────────────────
class _ChecklistFormSheet extends StatefulWidget {
  final List users;
  final ChecklistItem? existing;
  final void Function(ChecklistItem) onSave;
  final VoidCallback? onDelete;
  final String currentUserId;
  const _ChecklistFormSheet({
    required this.users,
    this.existing,
    required this.onSave,
    this.onDelete,
    required this.currentUserId,
  });

  @override
  State<_ChecklistFormSheet> createState() => _ChecklistFormSheetState();
}

class _ChecklistFormSheetState extends State<_ChecklistFormSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _customCatCtrl;
  late String _type;
  late String? _assigneeId;

  static const _presets = [
    '自訂 (Custom)',
    '服飾 (Clothing)',
    '3C電子 (Electronics)',
    '盥洗用品 (Toiletries)',
    '證件文件 (Documents)',
    '其他 (Other)',
  ];
  late String _selectedCategory;
  bool _titleError = false;
  bool _assigneeError = false;

  String get _finalCategory => _selectedCategory == '自訂 (Custom)'
      ? _customCatCtrl.text.trim()
      : _selectedCategory;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _type = e?.type ?? 'PERSONAL';
    _assigneeId = e?.assigneeId;
    final existingCat = e?.category ?? '';
    _selectedCategory = _presets.contains(existingCat) ? existingCat : '自訂 (Custom)';
    _customCatCtrl = TextEditingController(
      text: _presets.contains(existingCat) ? '' : existingCat,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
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
                  isEdit ? '編輯項目' : '新增清單項目',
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
            TextField(
              controller: _titleCtrl,
              onChanged: (_) {
                if (_titleError && _titleCtrl.text.trim().isNotEmpty) {
                  setState(() => _titleError = false);
                }
              },
              style: _titleError ? const TextStyle(color: Colors.red) : null,
              decoration: InputDecoration(
                labelText: _titleError ? '項目名稱 *' : '項目名稱 *',
                labelStyle: _titleError
                    ? const TextStyle(color: Colors.red)
                    : null,
                hintText: _titleError ? '請輸入項目名稱！' : '例：護照',
                hintStyle: _titleError
                    ? const TextStyle(color: Colors.red)
                    : null,
                enabledBorder: _titleError
                    ? const UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.red),
                      )
                    : null,
                focusedBorder: _titleError
                    ? const UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.red, width: 2),
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            // Task 4.1: category dropdown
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
            const SizedBox(height: 16),
            // 類型切換
            const Text(
              '清單類型',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                _typeChip('我的行李', 'PERSONAL'),
                const SizedBox(width: 8),
                _typeChip('共同清單', 'GROUP'),
              ],
            ),
            if (_type == 'GROUP') ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    '指派給',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _assigneeError
                          ? Colors.red
                          : AppColors.textSecondary,
                    ),
                  ),
                  if (_assigneeError)
                    const Padding(
                      padding: EdgeInsets.only(left: 8.0),
                      child: Text(
                        '⚠ 請選擇負責人',
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: widget.users.map((u) {
                  final sel = _assigneeId == u.id;
                  return ChoiceChip(
                    label: Text(u.name),
                    selected: sel,
                    onSelected: (_) {
                      setState(() {
                        _assigneeId = u.id;
                        if (_assigneeError) _assigneeError = false;
                      });
                    },
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: sel
                          ? AppColors.surfaceCard
                          : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: 16),
            // ── Delete (edit mode only) ──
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
                    '刪除此項目',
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

  Widget _typeChip(String label, String value) {
    final sel = _type == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _type = value;
          if (_type == 'PERSONAL') _assigneeError = false;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: sel ? AppColors.primary : AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(
            color: sel ? AppColors.primary : AppColors.divider,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: sel ? AppColors.surfaceCard : AppColors.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('確認刪除'),
        content: const Text('確定要刪除這項目嗎？'),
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
    bool hasError = false;

    if (_titleCtrl.text.trim().isEmpty) {
      _titleError = true;
      hasError = true;
    }

    if (_type == 'GROUP' && _assigneeId == null) {
      _assigneeError = true;
      hasError = true;
    }

    if (hasError) {
      setState(() {});
      return;
    }
    widget.onSave(
      ChecklistItem(
        id:
            widget.existing?.id ??
            'cl_${DateTime.now().millisecondsSinceEpoch}',
        tripId: 'trip-001',
        title: _titleCtrl.text.trim(),
        type: _type,
        category: _finalCategory.isEmpty ? null : _finalCategory,
        assigneeId: _type == 'GROUP' ? _assigneeId : null,
        ownerId:
            widget.existing?.ownerId ??
            (_type == 'PERSONAL' ? widget.currentUserId : null),
        isCompleted: widget.existing?.isCompleted ?? false,
      ),
    );
    Navigator.pop(context);
  }
}
