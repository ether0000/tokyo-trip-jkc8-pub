import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';
import '../models/hotel_model.dart';
import '../providers/hotel_provider.dart';
import '../providers/trip_provider.dart';
import '../providers/places_provider.dart';
import '../utils/places_helper.dart';

class HotelsScreen extends ConsumerWidget {
  const HotelsScreen({Key? key}) : super(key: key);

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      debugPrint('Could not launch $url');
    }
  }

  void _showEditSheet(BuildContext context, WidgetRef ref, {Hotel? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditHotelSheet(existing: existing),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hotelsAsync = ref.watch(hotelListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('住宿資訊', style: TextStyle(fontWeight: FontWeight.w800)),
        centerTitle: false,
      ),
      body: hotelsAsync.when(
        data: (hotels) {
          if (hotels.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.hotel_outlined, size: 64, color: AppColors.textMuted),
                  const SizedBox(height: 16),
                  const Text('尚未加入住宿資訊', style: TextStyle(color: AppColors.textMuted, fontSize: 16)),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => _showEditSheet(context, ref),
                    icon: const Icon(Icons.add),
                    label: const Text('新增第一筆住宿'),
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: hotels.length,
            itemBuilder: (context, index) {
              final hotel = hotels[index];
              return _HotelCard(
                hotel: hotel,
                onTap: () => _showEditSheet(context, ref, existing: hotel),
                onMap: () => _launchUrl('https://maps.google.com/?q=${Uri.encodeComponent(hotel.name + " " + hotel.address)}'),
                onBooking: hotel.bookingLink != null ? () => _launchUrl(hotel.bookingLink!) : null,
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('載入失敗: $err')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showEditSheet(context, ref),
        child: const Icon(Icons.add),
        tooltip: '新增住宿',
      ),
    );
  }
}

class _HotelCard extends StatelessWidget {
  final Hotel hotel;
  final VoidCallback onTap;
  final VoidCallback onMap;
  final VoidCallback? onBooking;

  const _HotelCard({
    required this.hotel,
    required this.onTap,
    required this.onMap,
    this.onBooking,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      hotel.name,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.textPrimary),
                    ),
                  ),
                  const Icon(Icons.edit_outlined, size: 18, color: AppColors.textMuted),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.location_on, size: 14, color: AppColors.primary),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      hotel.address,
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const Divider(height: 32, thickness: 1),
              Row(
                children: [
                  _DateBox(label: 'Check-in', date: hotel.checkIn),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Icon(Icons.arrow_forward_rounded, color: AppColors.textMuted, size: 16),
                  ),
                  _DateBox(label: 'Check-out', date: hotel.checkOut, alignRight: true),
                ],
              ),
              if (hotel.bookingLink != null || hotel.bookingReference != null) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    if (hotel.bookingLink != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onBooking,
                          icon: const Icon(Icons.link, size: 16),
                          label: const Text('訂房連結', style: TextStyle(fontSize: 13)),
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    if (hotel.bookingLink != null && hotel.bookingReference != null) const SizedBox(width: 8),
                    if (hotel.bookingReference != null)
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.divider),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('預約編號', style: TextStyle(fontSize: 10, color: AppColors.textMuted)),
                              Text(hotel.bookingReference!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DateBox extends StatelessWidget {
  final String label;
  final DateTime date;
  final bool alignRight;

  const _DateBox({required this.label, required this.date, this.alignRight = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: alignRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(
            DateFormat('MM/dd (E)').format(date),
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.textPrimary),
          ),
          Text(
            DateFormat('HH:mm').format(date),
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _EditHotelSheet extends ConsumerStatefulWidget {
  final Hotel? existing;
  const _EditHotelSheet({this.existing});

  @override
  ConsumerState<_EditHotelSheet> createState() => _EditHotelSheetState();
}

class _EditHotelSheetState extends ConsumerState<_EditHotelSheet> {
  late TextEditingController _nameCtrl;
  late TextEditingController _addrCtrl;
  late TextEditingController _refCtrl;
  late TextEditingController _linkCtrl;
  late DateTime _checkIn;
  late DateTime _checkOut;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final h = widget.existing;
    _nameCtrl = TextEditingController(text: h?.name ?? '');
    _addrCtrl = TextEditingController(text: h?.address ?? '');
    _refCtrl = TextEditingController(text: h?.bookingReference ?? '');
    _linkCtrl = TextEditingController(text: h?.bookingLink ?? '');
    _checkIn = h?.checkIn ?? DateTime.now();
    _checkOut = h?.checkOut ?? DateTime.now().add(const Duration(days: 1));
  }

  Future<void> _save() async {
    if (_nameCtrl.text.isEmpty) return;
    setState(() => _isSaving = true);
    try {
      final tripId = ref.read(currentTripProvider);

      final hotel = Hotel(
        hotelId: widget.existing?.hotelId ?? 'hotel_${DateTime.now().millisecondsSinceEpoch}',
        tripId: tripId,
        name: _nameCtrl.text,
        address: _addrCtrl.text,
        checkIn: _checkIn,
        checkOut: _checkOut,
        bookingReference: _refCtrl.text.isEmpty ? null : _refCtrl.text,
        bookingLink: _linkCtrl.text.isEmpty ? null : _linkCtrl.text,
      );

      await ref.read(hotelActionsProvider).saveHotel(hotel);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('儲存失敗: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _delete() async {
    if (widget.existing == null) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('刪除住宿'),
        content: const Text('確定要刪除此住宿資訊嗎？'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('刪除', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true) {
      await ref.read(hotelActionsProvider).deleteHotel(widget.existing!.hotelId);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (_, scroll) => Container(
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.all(24),
        child: ListView(
          controller: scroll,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(widget.existing == null ? '新增住宿' : '編輯住宿', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                if (_isSaving) const CircularProgressIndicator() else IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
              ],
            ),
            const SizedBox(height: 24),
            _inputField('飯店名稱', _nameCtrl, icon: Icons.hotel_rounded, isRequired: true),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () async {
                final repo = ref.read(placesRepositoryProvider);
                final p = await showSearch<PlaceSearchResult?>(
                  context: context,
                  delegate: GooglePlacesSearchDelegate(repository: repo),
                );
                if (p != null) {
                  setState(() {
                    _nameCtrl.text = p.description.split(',').first;
                    _addrCtrl.text = p.description;
                  });
                }
              },
              child: AbsorbPointer(child: _inputField('地點搜尋 (可自動帶入)', _addrCtrl, icon: Icons.search_rounded)),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _dateTimeTile('Check-in', _checkIn, (d) => setState(() => _checkIn = d))),
                const SizedBox(width: 12),
                Expanded(child: _dateTimeTile('Check-out', _checkOut, (d) => setState(() => _checkOut = d))),
              ],
            ),
            const SizedBox(height: 16),
            _inputField('預約編號 (選填)', _refCtrl, icon: Icons.confirmation_number_outlined),
            const SizedBox(height: 16),
            _inputField('訂房連結 (選填)', _linkCtrl, icon: Icons.link_rounded),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _save,
                style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                child: const Text('儲存住宿資訊', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
            if (widget.existing != null) ...[
              const SizedBox(height: 12),
              TextButton(onPressed: _delete, child: const Text('刪除此住宿', style: TextStyle(color: Colors.red))),
            ],
          ],
        ),
      ),
    );
  }

  Widget _inputField(String label, TextEditingController ctrl, {required IconData icon, bool isRequired = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
        const SizedBox(height: 8),
        TextField(
          controller: ctrl,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 20),
            hintText: isRequired ? '必填' : '可選',
            filled: true,
            fillColor: AppColors.surface,
          ),
        ),
      ],
    );
  }

  Widget _dateTimeTile(String label, DateTime current, Function(DateTime) onPicked) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final d = await showDatePicker(context: context, initialDate: current, firstDate: DateTime(2020), lastDate: DateTime(2030));
            if (d != null) {
              if (!mounted) return;
              final t = await showTimePicker(context: context, initialTime: timeOfDate(current));
              if (t != null) {
                onPicked(DateTime(d.year, d.month, d.day, t.hour, t.minute));
              }
            }
          },
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.divider)),
            child: Row(
              children: [
                const Icon(Icons.calendar_month, size: 16, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(DateFormat('MM/dd HH:mm').format(current), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  TimeOfDay timeOfDate(DateTime d) => TimeOfDay(hour: d.hour, minute: d.minute);
}
