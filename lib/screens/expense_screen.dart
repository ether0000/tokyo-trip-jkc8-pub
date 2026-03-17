import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../providers/expense_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';
import '../repositories/mock_repository.dart';
import '../models/user_model.dart';
import '../utils/debt_simplifier.dart';
import '../widgets/custom_numpad.dart';
import '../services/exchange_rate_service.dart';
import '../models/expense_type.dart';
import '../models/view_mode.dart';
import '../models/expense_model.dart';
import '../providers/user_provider.dart';

class ExpenseScreen extends ConsumerStatefulWidget {
  const ExpenseScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends ConsumerState<ExpenseScreen> {
  DateTime? _filterDate;
  String? _filterCategory;
  ViewMode _viewMode = ViewMode.group;
  bool _showMockedAmounts = false;

  @override
  Widget build(BuildContext context) {
    final expenseAsync = ref.watch(expenseProvider);
    final currentUserId = ref.read(authProvider)?.id ?? 'Jenny';
    final settings = ref.watch(settingsProvider);
    final usersAsync = ref.watch(allUsersProvider);
    final users = usersAsync.value ?? [];

    return Scaffold(
      body: expenseAsync.when(
        data: (state) {
          var items = state.items;
          final rate = state.exchangeRate;

          // category filter
          if (_filterCategory != null) {
            items = items.where((e) => e.category == _filterCategory).toList();
          }

          // date filter
          if (_filterDate != null) {
            items = items.where((e) {
              final d = e.createdAt;
              return d.year == _filterDate!.year &&
                  d.month == _filterDate!.month &&
                  d.day == _filterDate!.day;
            }).toList();
          }

          // view mode calculation and filtering
          double totalTwd = 0;
          if (_viewMode == ViewMode.group) {
            items = items.where((e) => e.type == ExpenseType.group).toList();
            totalTwd = items.fold<double>(0, (s, e) => s + e.amountTwd);
          } else {
            items = items.where((e) {
              if (e.type == ExpenseType.personal) {
                return e.paidById == currentUserId;
              } else {
                return e.splitWithIds.contains(currentUserId) ||
                    e.paidById == currentUserId;
              }
            }).toList();

            totalTwd = items.fold<double>(0, (s, item) {
              if (item.type == ExpenseType.personal &&
                  item.paidById == currentUserId) {
                return s + item.amountTwd;
              } else if (item.type == ExpenseType.group &&
                  item.splitWithIds.contains(currentUserId)) {
                final splitCount = item.splitWithIds.isEmpty
                    ? 1
                    : item.splitWithIds.length;
                return s + (item.amountTwd / splitCount);
              }
              return s;
            });
          }

          // Security Filter
          items = items
              .where(
                (e) =>
                    e.type == ExpenseType.group || e.paidById == currentUserId,
              )
              .toList();

          final isMasked = settings.hideExpenseAmount && !_showMockedAmounts;

          return Column(
            children: [
              // ── 匯率 + 總計 banner ──
              Container(
                margin: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    // 視角切換器
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(50),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _viewMode = ViewMode.group),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: _viewMode == ViewMode.group
                                      ? AppColors.primary
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(50),
                                ),
                                child: Text(
                                  '團體總計',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontWeight: _viewMode == ViewMode.group
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                    color: _viewMode == ViewMode.group
                                        ? AppColors.surfaceCard
                                        : AppColors.textPrimary,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _viewMode = ViewMode.personal),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: _viewMode == ViewMode.personal
                                      ? AppColors.primary
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(50),
                                ),
                                child: Text(
                                  '我的總花費',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontWeight: _viewMode == ViewMode.personal
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                    color: _viewMode == ViewMode.personal
                                        ? AppColors.surfaceCard
                                        : AppColors.textPrimary,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.currency_exchange_rounded,
                            color: AppColors.secondaryLight,
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '1 JPY ≈ ${rate.toStringAsFixed(3)} TWD',
                                style: const TextStyle(
                                  color: AppColors.surfaceCard,
                                  fontSize: 12,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              Row(
                                children: [
                                  Text(
                                    isMasked
                                        ? '總計 ****'
                                        : '總計 NT\$ ${NumberFormat('#,###').format(totalTwd.round())}',
                                    style: const TextStyle(
                                      color: AppColors.surfaceCard,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  if (settings.hideExpenseAmount) ...[
                                    const SizedBox(width: 8),
                                    GestureDetector(
                                      onTap: () => setState(
                                        () => _showMockedAmounts =
                                            !_showMockedAmounts,
                                      ),
                                      child: Icon(
                                        _showMockedAmounts
                                            ? Icons.visibility
                                            : Icons.visibility_off,
                                        color: AppColors.surfaceCard,
                                        size: 20,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                          const Spacer(),
                          // 結算按鈕
                          if (_viewMode == ViewMode.group)
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.accent,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(50),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                              ),
                              onPressed: () => _showSettlement(
                                context,
                                state.items,
                                users.map((u) => u.id).toList(),
                                users,
                              ),
                              icon: const Icon(
                                Icons.calculate_rounded,
                                size: 16,
                              ),
                              label: const Text(
                                '結算',
                                style: TextStyle(fontSize: 13),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // ── Date filter bar ──
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  children: [
                    _DateChip(
                      label: '全部',
                      selected: _filterDate == null,
                      onTap: () => setState(() => _filterDate = null),
                    ),
                    ...{
                      for (final item in state.items)
                        DateTime(
                          item.createdAt.year,
                          item.createdAt.month,
                          item.createdAt.day,
                        ),
                    }.map(
                      (d) => _DateChip(
                        label: DateFormat('MM/dd').format(d),
                        selected:
                            _filterDate != null &&
                            _filterDate!.year == d.year &&
                            _filterDate!.month == d.month &&
                            _filterDate!.day == d.day,
                        onTap: () => setState(() => _filterDate = d),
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
                    _DateChip(
                      label: '全部分類',
                      selected: _filterCategory == null,
                      onTap: () => setState(() => _filterCategory = null),
                    ),
                    ...[
                      'Food',
                      'Transport',
                      'Shopping',
                      'Hotel',
                      'Tickets',
                      'Other',
                    ].map((c) {
                      final uiCat = c == 'Food'
                          ? '餐飲'
                          : c == 'Transport'
                          ? '交通'
                          : c == 'Shopping'
                          ? '購物'
                          : c == 'Hotel'
                          ? '住宿'
                          : c == 'Tickets'
                          ? '門票'
                          : '其他';
                      return _DateChip(
                        label: uiCat,
                        selected: _filterCategory == c,
                        onTap: () => setState(() => _filterCategory = c),
                      );
                    }),
                  ],
                ),
              ),
              const Divider(height: 1),

              // ── 帳目列表 ──
              Expanded(
                child: items.isEmpty
                    ? const Center(
                        child: Text(
                          '尚無帳目，點 + 新增',
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 80),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, i) {
                          final item = items[i];
                          final payer = users.isEmpty
                              ? User(id: item.paidById, name: '載入中...')
                              : users.firstWhere(
                                  (u) => u.id == item.paidById,
                                  orElse: () => users.first,
                                );
                          return _ExpenseTile(
                            item: item,
                            payer: payer,
                            isMasked: isMasked,
                            onEdit: () =>
                                _showEditExpense(context, ref, users, item),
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
        heroTag: 'expense_fab',
        onPressed: () => _showAddExpense(context, ref, users),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }

  void _showAddExpense(BuildContext context, WidgetRef ref, List users) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ExpenseFormSheet(
        rate: ref.read(expenseProvider).value?.exchangeRate ?? 0.215,
        users: users,
        onSave: (item) =>
            ref.read(expenseProvider.notifier).add(item, 'trip-001'),
        currentUserId: ref.read(authProvider)?.id ?? 'Jenny',
      ),
    );
  }

  void _showEditExpense(
    BuildContext context,
    WidgetRef ref,
    List users,
    Expense existing,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ExpenseFormSheet(
        rate: ref.read(expenseProvider).value?.exchangeRate ?? 0.215,
        users: users,
        existing: existing,
        onSave: (item) =>
            ref.read(expenseProvider.notifier).updateItem(item, 'trip-001'),
        onDelete: () =>
            ref.read(expenseProvider.notifier).remove(existing.id, 'trip-001'),
        currentUserId: ref.read(authProvider)?.id ?? 'Jenny',
      ),
    );
  }

  void _showSettlement(
    BuildContext context,
    List<Expense> items,
    List<String> userIds,
    List<User> users,
  ) {
    final balances = DebtSimplifier.calcBalances(
      items: items,
      allUserIds: userIds,
    );
    final transfers = DebtSimplifier.simplify(balances);

    final grouped = <String, List<DebtTransfer>>{};
    for (final t in transfers) {
      grouped.putIfAbsent(t.toId, () => []).add(t);
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          '分帳結算',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        content: transfers.isEmpty
            ? const Text('大家都扯平了！🎉')
            : SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      '最少轉帳清單：',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...grouped.entries.map((entry) {
                      final toUser = users.firstWhere(
                        (u) => u.id == entry.key,
                        orElse: () => users.first,
                      );
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 8, bottom: 4),
                            child: Text(
                              '${toUser.name} 收',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          ...entry.value.map((t) {
                            final fromUser = users.firstWhere(
                              (u) => u.id == t.fromId,
                              orElse: () => users.first,
                            );
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.divider),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    '${fromUser.name}  →  ',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.accent,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    'NT\$ ${t.amount.round()}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      );
                    }),
                  ],
                ),
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('關閉', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }
}

// ── Date filter chip ─────────────────────────────────────────────
class _DateChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _DateChip({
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

// ── 帳目 Tile ───────────────────────────────────────────────────
class _ExpenseTile extends ConsumerWidget {
  final Expense item;
  final dynamic payer;
  final VoidCallback onEdit;
  final bool isMasked;

  const _ExpenseTile({
    required this.item,
    required this.payer,
    required this.onEdit,
    required this.isMasked,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final symbol = item.currency == 'JPY' ? '¥' : 'NT\$';
    final dateStr = DateFormat('MM/dd').format(item.createdAt);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.primaryLight,
              backgroundImage:
                  (payer.avatarUrl != null &&
                      payer.avatarUrl!.startsWith('http'))
                  ? NetworkImage(payer.avatarUrl!)
                  : null,
              child:
                  (payer.avatarUrl == null ||
                      !payer.avatarUrl!.startsWith('http'))
                  ? Text(
                      payer.name.substring(0, 1),
                      style: const TextStyle(
                        color: AppColors.surfaceCard,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    item.type == ExpenseType.personal
                        ? '付款：${payer.name}  ·  個人花費  ·  $dateStr'
                        : '付款：${payer.name}  ·  分攤 ${item.splitWithIds.length} 人  ·  $dateStr',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  isMasked
                      ? '****'
                      : '$symbol ${NumberFormat('#,###').format(item.amount.round())}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    fontSize: 15,
                  ),
                ),
                if (!isMasked)
                  Text(
                    '≈ NT\$ ${item.amountTwd.round()}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 4),
            IconButton(
              icon: Icon(
                item.isSettled
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: item.isSettled ? Colors.green : AppColors.textMuted,
                size: 20,
              ),
              onPressed: () => ref
                  .read(expenseProvider.notifier)
                  .toggleSettled(item, 'trip-001'),
            ),
            const SizedBox(width: 4),
            IconButton(
              icon: const Icon(
                Icons.edit_rounded,
                color: AppColors.textMuted,
                size: 18,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: onEdit,
            ),
          ],
        ),
      ),
    );
  }
}

// ── 新增/編輯帳目 Sheet ────────────────────────────────────────────────
class ExpenseFormSheet extends StatefulWidget {
  final double rate;
  final List users;
  final Expense? existing;
  final void Function(Expense) onSave;
  final VoidCallback? onDelete;
  final String currentUserId;

  const ExpenseFormSheet({
    required this.rate,
    required this.users,
    this.existing,
    required this.onSave,
    this.onDelete,
    required this.currentUserId,
  });

  @override
  State<ExpenseFormSheet> createState() => _ExpenseFormSheetState();
}

class _ExpenseFormSheetState extends State<ExpenseFormSheet> {
  final _titleCtrl = TextEditingController();
  String _amountStr = '0';
  String _currency = 'JPY';
  late String _paidById;
  late List<String> _splitWith;
  late DateTime _selectedDate;
  double _exchangeRate = 0.215;
  late ExpenseType _type;
  String? _category;
  late final TextEditingController _customCatCtrl = TextEditingController();
  bool _isSettled = false;
  bool _isEdit = false;
  bool _rateFetching = false;
  bool _titleError = false;
  bool _amountError = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _isEdit = e != null;
    _titleCtrl.text = e?.title ?? '';
    _amountStr = e != null ? e.amount.toStringAsFixed(0) : '0';
    _currency = e?.currency ?? 'JPY';
    _paidById = e?.paidById ?? widget.currentUserId;
    _splitWith = e != null
        ? List.from(e.splitWithIds)
        : widget.users.map<String>((u) => u.id as String).toList();
    _selectedDate = e?.createdAt ?? DateTime.now();
    _exchangeRate = e?.exchangeRate ?? widget.rate;
    _type = e != null
        ? ExpenseType.values.firstWhere(
            (t) => t.name.toUpperCase() == e.type.name.toUpperCase(),
            orElse: () => ExpenseType.group,
          )
        : ExpenseType.group;
    _category = e?.category;
    if (_category != null && ![
      'Food',
      'Transport',
      'Shopping',
      'Hotel',
      'Tickets',
    ].contains(_category)) {
      _customCatCtrl.text = _category!;
      _category = 'Other';
    }
    _isSettled = e?.isSettled ?? false;
    // Task 2.1: Fetch rate for the expense date on open
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _fetchRate(_selectedDate),
    );
  }

  Future<void> _fetchRate(DateTime date) async {
    setState(() => _rateFetching = true);
    final rate = await ExchangeRateService.fetchRate(date);
    if (mounted)
      setState(() {
        _exchangeRate = rate;
        _rateFetching = false;
      });
  }

  double get _amount => double.tryParse(_amountStr) ?? 0;
  double get _amountTwd =>
      _currency == 'JPY' ? _amount * _exchangeRate : _amount;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
      // Task 2.1: re-fetch rate for new date
      _fetchRate(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      maxChildSize: 0.95,
      minChildSize: 0.6,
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
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  Text(
                    _isEdit ? '編輯帳目' : '新增帳目',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _save,
                    child: const Text(
                      '儲存',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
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
                  _label('帳目名稱*'),
                  TextField(
                    controller: _titleCtrl,
                    onChanged: (_) {
                      if (_titleError && _titleCtrl.text.trim().isNotEmpty) {
                        setState(() => _titleError = false);
                      }
                    },
                    style: _titleError
                        ? const TextStyle(color: Colors.red)
                        : null,
                    decoration: InputDecoration(
                      hintText: _titleError ? '請輸入帳目名稱！' : '例：拉麵 一蘭',
                      hintStyle: _titleError
                          ? const TextStyle(color: Colors.red)
                          : null,
                      enabledBorder: _titleError
                          ? UnderlineInputBorder(
                              borderSide: const BorderSide(color: Colors.red),
                            )
                          : null,
                      focusedBorder: _titleError
                          ? UnderlineInputBorder(
                              borderSide: const BorderSide(
                                color: Colors.red,
                                width: 2,
                              ),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 類型
                  _label('類型'),
                  Row(
                    children: [
                      ChoiceChip(
                        label: const Text('Group Expense'),
                        selected: _type == ExpenseType.group,
                        onSelected: (_) =>
                            setState(() => _type = ExpenseType.group),
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: _type == ExpenseType.group
                              ? AppColors.surfaceCard
                              : AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('Personal Expense'),
                        selected: _type == ExpenseType.personal,
                        onSelected: (_) =>
                            setState(() => _type = ExpenseType.personal),
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: _type == ExpenseType.personal
                              ? AppColors.surfaceCard
                              : AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 分類
                  _label('分類'),
                  DropdownButtonFormField<String>(
                    value:
                        [
                          'Food',
                          'Transport',
                          'Shopping',
                          'Hotel',
                          'Tickets',
                          'Other',
                        ].contains(_category)
                        ? _category
                        : null,
                    hint: const Text('選擇分類'),
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: AppColors.divider),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: AppColors.divider),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Food', child: Text('餐飲 (Food)')),
                      DropdownMenuItem(
                        value: 'Transport',
                        child: Text('交通 (Transport)'),
                      ),
                      DropdownMenuItem(
                        value: 'Shopping',
                        child: Text('購物 (Shopping)'),
                      ),
                      DropdownMenuItem(
                        value: 'Hotel',
                        child: Text('住宿 (Hotel)'),
                      ),
                      DropdownMenuItem(
                        value: 'Tickets',
                        child: Text('門票 (Tickets)'),
                      ),
                      DropdownMenuItem(
                        value: 'Other',
                        child: Text('其他 (Other)'),
                      ),
                    ],
                    onChanged: (v) => setState(() {
                      _category = v;
                      if (v != 'Other') _customCatCtrl.clear();
                    }),
                  ),
                  if (_category == 'Other') ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: _customCatCtrl,
                      decoration: const InputDecoration(
                        hintText: '輸入自訂分類名稱 (如：保險)...',
                        labelText: '自訂事項 (Other Detail)',
                        filled: true,
                        fillColor: AppColors.surface,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                  const SizedBox(height: 16),

                  // 日期
                  _label('日期'),
                  GestureDetector(
                    onTap: _pickDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.divider,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_rounded,
                            size: 16,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            DateFormat(
                              'yyyy/MM/dd (E)',
                              'zh_TW',
                            ).format(_selectedDate),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 匯率顯示（唯讀，API 自動帶入）
                  _label('匯率 (1 JPY = ? TWD)'),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.currency_exchange_rounded,
                          size: 16,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 8),
                        if (_rateFetching)
                          const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary,
                            ),
                          )
                        else
                          Text(
                            _exchangeRate.toStringAsFixed(4),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        const SizedBox(width: 8),
                        Text(
                          _rateFetching ? '取得中…' : '（依消費日期 API 帶入）',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 金額顯示 + NumPad
                  _label('金額'),
                  Row(
                    children: [
                      // 幣別切換
                      ChoiceChip(
                        label: const Text('JPY ¥'),
                        selected: _currency == 'JPY',
                        onSelected: (_) => setState(() => _currency = 'JPY'),
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: _currency == 'JPY'
                              ? AppColors.surfaceCard
                              : AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('TWD NT\$'),
                        selected: _currency == 'TWD',
                        onSelected: (_) => setState(() => _currency = 'TWD'),
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: _currency == 'TWD'
                              ? AppColors.surfaceCard
                              : AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.primary, width: 2),
                    ),
                    child: Column(
                      children: [
                        Text(
                          "${_currency == 'JPY' ? '¥' : 'NT\$'} $_amountStr",
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w800,
                            color: _amountError
                                ? Colors.red
                                : AppColors.textPrimary,
                          ),
                        ),
                        if (_currency == 'JPY')
                          Text(
                            '≈ NT\$ ${_amountTwd.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  CustomNumPad(
                    onNumberTap: (v) => setState(() {
                      if (_amountError) _amountError = false;
                      if (_amountStr == '0' && v != '.') {
                        _amountStr = v;
                      } else {
                        _amountStr += v;
                      }
                    }),
                    onBackspaceTap: () => setState(() {
                      if (_amountError) _amountError = false;
                      _amountStr = _amountStr.length > 1
                          ? _amountStr.substring(0, _amountStr.length - 1)
                          : '0';
                    }),
                    onSubmit: _save,
                    exchangeRate: _currency == 'JPY' ? _exchangeRate : null,
                  ),
                  const SizedBox(height: 20),

                  // 付款人
                  _label('付款人'),
                  Wrap(
                    spacing: 8,
                    children: widget.users.map((u) {
                      final selected = _paidById == u.id;
                      return ChoiceChip(
                        label: Text(u.name),
                        selected: selected,
                        onSelected: (_) => setState(() => _paidById = u.id),
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: selected
                              ? AppColors.surfaceCard
                              : AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // 分攤對象
                  if (_type == ExpenseType.group) ...[
                    _label('分攤對象'),
                    Wrap(
                      spacing: 8,
                      children: widget.users.map((u) {
                        final sel = _splitWith.contains(u.id);
                        return FilterChip(
                          label: Text(u.name),
                          selected: sel,
                          onSelected: (v) => setState(() {
                            if (v) {
                              _splitWith.add(u.id);
                            } else {
                              _splitWith.remove(u.id);
                            }
                          }),
                          selectedColor: AppColors.secondary.withOpacity(0.25),
                          checkmarkColor: AppColors.secondary,
                          labelStyle: TextStyle(
                            color: sel
                                ? AppColors.secondary
                                : AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                  // ── Delete (edit mode only, Task 2.2) ──
                  if (widget.onDelete != null) ...[
                    _sectionTitle('其他設定'),
                    const SizedBox(height: 12),
                    _SettingToggle(
                      label: '提前結清 (不計入分帳)',
                      value: _isSettled,
                      onChanged: (v) => setState(() => _isSettled = v),
                      icon: Icons.check_circle_outline_rounded,
                    ),
                    const SizedBox(height: 24),
                    if (_isEdit)
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            widget.onDelete?.call();
                          },
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: const Text('刪除此筆帳目'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.accent,
                            side: const BorderSide(color: AppColors.accent),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 40),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColors.textSecondary,
      ),
    ),
  );

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('確認刪除'),
        content: const Text('確定要刪除這筆帳目嗎？'),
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
    if (_titleCtrl.text.trim().isEmpty) {
      setState(() => _titleError = true);
      return;
    }
    if (_amount <= 0) {
      setState(() => _amountError = true);
      return;
    }

    if (_type == ExpenseType.group && _splitWith.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('團體帳目請至少選擇一位分攤人'),
          backgroundColor: AppColors.accent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final item = Expense(
      id: widget.existing?.id ?? 'exp_${DateTime.now().millisecondsSinceEpoch}',
      tripId: widget.existing?.tripId ?? 'trip-001',
      title: _titleCtrl.text.trim(),
      paidById: _paidById,
      amount: _amount,
      currency: _currency,
      amountTwd: _amountTwd,
      exchangeRate: _exchangeRate,
      type: _type,
      splitWithIds: _type == ExpenseType.group ? _splitWith : [],
      category: _category == 'Other' && _customCatCtrl.text.isNotEmpty
          ? _customCatCtrl.text.trim()
          : _category,
      isSettled: _isSettled,
      createdAt: _selectedDate,
    );

    widget.onSave(item);
    Navigator.pop(context);
  }

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 12),
    child: Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        color: AppColors.textPrimary,
      ),
    ),
  );
}

class _SettingToggle extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final IconData icon;

  const _SettingToggle({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          const Spacer(),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }
}
