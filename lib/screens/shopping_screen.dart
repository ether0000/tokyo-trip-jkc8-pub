import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../utils/places_helper.dart';
import '../theme/app_theme.dart';
import '../providers/shopping_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/bookmark_provider.dart';
import '../providers/user_provider.dart';
import '../providers/expense_provider.dart';
import '../providers/places_provider.dart';
import '../providers/trip_provider.dart';
import '../models/shopping_item_model.dart';
import '../models/expense_model.dart';
import '../models/expense_type.dart';
import '../widgets/custom_numpad.dart';
import 'expense_screen.dart';

class ShoppingScreen extends ConsumerStatefulWidget {
  const ShoppingScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ShoppingScreen> createState() => _ShoppingScreenState();
}

class _ShoppingScreenState extends ConsumerState<ShoppingScreen> {
  String _statusFilter = '全部';

  @override
  Widget build(BuildContext context) {
    final shoppingAsync = ref.watch(shoppingProvider);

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
              Tab(text: '自用項目'),
              Tab(text: '代購清單'),
            ],
          ),
        ),
        body: shoppingAsync.when(
          data: (state) {
            return Column(
              children: [
                _buildStatusFilter(),
                Expanded(
                  child: TabBarView(
                    children: [
                      _ShoppingTab(
                        items: state.items.where((i) => !i.isProxy).toList(),
                        statusFilter: _statusFilter,
                      ),
                      _ShoppingTab(
                        items: state.items.where((i) => i.isProxy).toList(),
                        statusFilter: _statusFilter,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(child: Text('Error: $err')),
        ),
        floatingActionButton: FloatingActionButton(
          heroTag: 'shopping_fab',
          onPressed: () => _showForm(context),
          child: const Icon(Icons.add_rounded),
        ),
      ),
    );
  }

  Widget _buildStatusFilter() {
    return Container(
      height: 48,
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: ['全部', '未買', '已買']
            .map(
              (s) => _FilterChip(
                label: s,
                selected: _statusFilter == s,
                onTap: () => setState(() => _statusFilter = s),
              ),
            )
            .toList(),
      ),
    );
  }

  void _showForm(BuildContext context, [ShoppingItem? item]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ShoppingFormSheet(
        existing: item,
        onSave: (newItem) {
          if (item == null) {
            ref.read(shoppingProvider.notifier).add(newItem);
          } else {
            ref.read(shoppingProvider.notifier).updateItem(newItem);
          }
        },
      ),
    );
  }
}

class _ShoppingTab extends ConsumerWidget {
  final List<ShoppingItem> items;
  final String statusFilter;
  const _ShoppingTab({required this.items, required this.statusFilter});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var filtered = items;
    
    if (statusFilter == '未買') {
      filtered = filtered.where((e) => !e.isPurchased).toList();
    } else if (statusFilter == '已買') {
      filtered = filtered.where((e) => e.isPurchased).toList();
    }

    final bookmarksAsync = ref.watch(bookmarkProvider);

    if (filtered.isEmpty) {
      return const Center(
        child: Text('查無項目', style: TextStyle(color: AppColors.textMuted)),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      itemCount: filtered.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (ctx, i) {
        final item = filtered[i];
        final shopId = item.shopBookmarkId;
        final shop = (shopId != null && bookmarksAsync.hasValue)
            ? bookmarksAsync.value?.where((b) => b.id == shopId).firstOrNull
            : null;
        return _ShoppingTile(item: item, shopName: item.location ?? shop?.name);
      },
    );
  }
}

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
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: selected ? Colors.white : AppColors.textPrimary,
          ),
        ),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.primary,
        backgroundColor: AppColors.surface,
        showCheckmark: false,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}

class _ShoppingTile extends ConsumerWidget {
  final ShoppingItem item;
  final String? shopName;
  const _ShoppingTile({required this.item, this.shopName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Slidable(
      key: ValueKey(item.id),
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => _showEditForm(context, ref),
            backgroundColor: Colors.blue.shade100,
            foregroundColor: Colors.blue.shade700,
            icon: Icons.edit_rounded,
            label: '編輯',
          ),
          SlidableAction(
            onPressed: (_) =>
                ref.read(shoppingProvider.notifier).remove(item.id),
            backgroundColor: AppColors.accent.withOpacity(0.1),
            foregroundColor: AppColors.accent,
            icon: Icons.delete_rounded,
            label: '刪除',
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          leading: Transform.scale(
            scale: 1.2,
            child: Checkbox(
              value: item.isPurchased,
              onChanged: (val) => _handleToggle(context, ref),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
              activeColor: Colors.green,
            ),
          ),
          title: Text(
            item.name,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              decoration: item.isPurchased ? TextDecoration.lineThrough : null,
              color: item.isPurchased
                  ? AppColors.textMuted
                  : AppColors.textPrimary,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (shopName != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on_rounded, size: 14, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          shopName!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.primary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              if (item.expectedPrice != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    '預估: ¥${NumberFormat('#,###').format(item.expectedPrice)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
          trailing: _buildBadge(),
        ),
      ),
    );
  }

  Widget _buildBadge() {
    final isProxy = item.isProxy;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: (isProxy ? Colors.orange : Colors.blue).withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: (isProxy ? Colors.orange : Colors.blue).withOpacity(0.5),
        ),
      ),
      child: Text(
        isProxy ? '🛍️ 代購: ${item.proxyName ?? '?'}' : '🙋‍♀️ 自用',
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: isProxy ? Colors.orange.shade800 : Colors.blue.shade800,
        ),
      ),
    );
  }

  void _handleToggle(BuildContext context, WidgetRef ref) {
    ref.read(shoppingProvider.notifier).togglePurchased(item);
    if (!item.isPurchased) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('「${item.name}」已買到！'),
          action: SnackBarAction(
            label: '去記帳',
            onPressed: () => _goToExpense(context, ref),
          ),
        ),
      );
    }
  }

  void _goToExpense(BuildContext context, WidgetRef ref) {
    final currentUser = ref.read(authProvider);
    final expenseState = ref.read(expenseProvider);
    final users = ref.read(allUsersProvider).value ?? [];

    // Pre-fill expense data
    final rate = expenseState.value?.exchangeRate ?? 0.215;
    final amount = item.expectedPrice ?? 0;

    final tripId = ref.read(currentTripProvider);
    final prefilledExpense = Expense(
      id: 'exp_from_shop_${DateTime.now().millisecondsSinceEpoch}',
      tripId: tripId,
      title: item.name,
      amount: amount,
      currency: 'JPY',
      amountTwd: amount * rate,
      exchangeRate: rate,
      category: 'Shopping',
      paidById: currentUser?.id ?? 'Jenny',
      splitWithIds: users.map((u) => u.id as String).toList(),
      createdAt: DateTime.now(),
      type: item.isProxy ? ExpenseType.personal : ExpenseType.group,
      isSettled: false,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ExpenseFormSheet(
        rate: expenseState.value?.exchangeRate ?? 0.215,
        users: users,
        existing: prefilledExpense,
        onSave: (exp) {
          ref.read(expenseProvider.notifier).add(exp, tripId);
        },
        currentUserId: currentUser?.id ?? 'Jenny',
      ),
    );
  }

  void _showEditForm(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ShoppingFormSheet(
        existing: item,
        onSave: (newItem) =>
            ref.read(shoppingProvider.notifier).updateItem(newItem),
      ),
    );
  }
}

class _ShoppingFormSheet extends ConsumerStatefulWidget {
  final ShoppingItem? existing;
  final void Function(ShoppingItem) onSave;

  const _ShoppingFormSheet({this.existing, required this.onSave});

  @override
  ConsumerState<_ShoppingFormSheet> createState() => _ShoppingFormSheetState();
}

class _ShoppingFormSheetState extends ConsumerState<_ShoppingFormSheet> {
  final _nameCtrl = TextEditingController();
  final _proxyNameCtrl = TextEditingController();
  bool _isProxy = false;
  String _amountStr = '0';
  late String _selectedCategory;
  late final TextEditingController _customCatCtrl = TextEditingController();

  final _locationCtrl = TextEditingController();
  final _mapCtrl = TextEditingController();
  double? _selectedLat;
  double? _selectedLng;
  String? _selectedPlaceId;
  String? _shopBookmarkId;

  static const _presets = [
    '自訂 (Custom)',
    '藥妝 (Pharmacy)',
    '零食 (Snacks)',
    '伴手禮 (Souvenirs)',
    '動漫周邊 (Anime)',
    '服飾 (Clothing)',
    '其他 (Other)',
  ];

  @override
  void initState() {
    super.initState();
    final existingCat = widget.existing?.category ?? '';
    _selectedCategory = _presets.contains(existingCat) ? existingCat : '自訂 (Custom)';
    _customCatCtrl.text = _presets.contains(existingCat) ? '' : existingCat;
    
    if (widget.existing != null) {
      final e = widget.existing!;
      _nameCtrl.text = e.name;
      _proxyNameCtrl.text = e.proxyName ?? '';
      _isProxy = e.isProxy;
      _amountStr = e.expectedPrice?.toStringAsFixed(0) ?? '0';
      _locationCtrl.text = e.location ?? '';
      _mapCtrl.text = e.googleMapUrl ?? '';
      _selectedLat = e.lat;
      _selectedLng = e.lng;
      _selectedPlaceId = e.placeId;
      _shopBookmarkId = e.shopBookmarkId;
    }
  }

  String get _finalCategory => _selectedCategory == '自訂 (Custom)'
      ? _customCatCtrl.text.trim()
      : _selectedCategory;

  double get _expectedPrice => double.tryParse(_amountStr) ?? 0;

  @override
  Widget build(BuildContext context) {
    final bookmarks = ref.watch(bookmarkProvider).value ?? [];
    final shopOptions = bookmarks
        .where((b) => b.category?.contains('Shop') ?? true)
        .toList();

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
                    widget.existing == null ? '新增購物' : '編輯購物',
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
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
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
                  _label('商品名稱 *'),
                  TextField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      hintText: '例：合利他命 EX Plus',
                    ),
                  ),
                  const SizedBox(height: 16),
                  _label('分類'),
                  DropdownButtonFormField<String>(
                    value: _selectedCategory,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: AppColors.divider),
                      ),
                    ),
                    items: _presets
                        .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedCategory = v ?? _presets.first),
                  ),
                  if (_selectedCategory == '自訂 (Custom)') ...[
                    const SizedBox(height: 16),
                    _label('自訂分類名稱'),
                    TextField(
                      controller: _customCatCtrl,
                      decoration: const InputDecoration(
                        hintText: '例：電器',
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  _label('購買目的'),
                  Row(
                    children: [
                      ChoiceChip(
                        label: const Text('我自己要的'),
                        selected: !_isProxy,
                        onSelected: (v) => setState(() => _isProxy = false),
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: !_isProxy
                              ? Colors.white
                              : AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('幫別人代購'),
                        selected: _isProxy,
                        onSelected: (v) => setState(() => _isProxy = true),
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: _isProxy
                              ? Colors.white
                              : AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  if (_isProxy) ...[
                    const SizedBox(height: 16),
                    _label('代購對象'),
                    TextField(
                      controller: _proxyNameCtrl,
                      decoration: const InputDecoration(hintText: '例：王小明'),
                    ),
                  ],
                  const SizedBox(height: 16),
                  _label('指定購買地點 (選填)'),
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
                        });

                        try {
                          final details = await repo.getPlaceDetails(p.placeId);
                          setState(() {
                            _selectedPlaceId = details.placeId;
                            _selectedLat = details.lat;
                            _selectedLng = details.lng;
                          });
                          _mapCtrl.text =
                              'https://www.google.com/maps/search/?api=1&query=$_selectedLat,$_selectedLng';
                        } catch (e) {
                          debugPrint("Places details fetch error: $e");
                        }
                      }
                    },
                    child: AbsorbPointer(
                      child: TextField(
                        controller: _locationCtrl,
                        decoration: const InputDecoration(
                          hintText: '點擊搜尋地點...',
                          prefixIcon: Icon(
                            Icons.location_on_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _label('預期價格 (JPY)'),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.primary, width: 2),
                    ),
                    child: Center(
                      child: Text(
                        "¥ ${NumberFormat('#,###').format(_expectedPrice)}",
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  CustomNumPad(
                    onNumberTap: (v) => setState(() {
                      if (_amountStr == '0' && v != '.') {
                        _amountStr = v;
                      } else {
                        if (v == '.' && _amountStr.contains('.')) return;
                        _amountStr += v;
                      }
                    }),
                    onBackspaceTap: () => setState(() {
                      _amountStr = _amountStr.length > 1
                          ? _amountStr.substring(0, _amountStr.length - 1)
                          : '0';
                    }),
                    onSubmit: _save,
                  ),
                  const SizedBox(height: 40),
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

  void _save() {
    if (_nameCtrl.text.isEmpty) return;
    final currentUser = ref.read(authProvider);
    final tripId = ref.read(currentTripProvider);
    
    final newItem = ShoppingItem(
      id:
          widget.existing?.id ??
          'shop_${DateTime.now().millisecondsSinceEpoch}',
      tripId: tripId,
      name: _nameCtrl.text,
      category: _finalCategory,
      creatorId: widget.existing?.creatorId ?? currentUser?.id ?? 'Jenny',
      creatorName: widget.existing?.creatorName ?? currentUser?.name ?? 'Jenny',
      isProxy: _isProxy,
      proxyName: _isProxy ? _proxyNameCtrl.text : null,
      expectedPrice: _expectedPrice,
      location: _locationCtrl.text.isEmpty ? null : _locationCtrl.text,
      placeId: _selectedPlaceId,
      lat: _selectedLat,
      lng: _selectedLng,
      googleMapUrl: _mapCtrl.text.isEmpty ? null : _mapCtrl.text,
      shopBookmarkId: _shopBookmarkId,
      isPurchased: widget.existing?.isPurchased ?? false,
      createdAt: widget.existing?.createdAt ?? DateTime.now(),
    );
    widget.onSave(newItem);
    Navigator.pop(context);
  }
}
