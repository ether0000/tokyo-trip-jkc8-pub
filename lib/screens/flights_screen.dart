import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:intl/intl.dart';

import '../theme/app_theme.dart';
import '../models/flight_model.dart';
import '../providers/flight_provider.dart';

class FlightsScreen extends ConsumerStatefulWidget {
  const FlightsScreen({super.key});

  @override
  ConsumerState<FlightsScreen> createState() => _FlightsScreenState();
}

class _FlightsScreenState extends ConsumerState<FlightsScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  bool _isLoading = false;

  void _searchFlight() async {
    final text = _searchCtrl.text.trim();
    if (text.isEmpty) return;

    setState(() => _isLoading = true);
    try {
      await ref.read(flightListProvider.notifier).addFlight(text);
      if (!mounted) return;
      _searchCtrl.clear();
      FocusScope.of(context).unfocus();
    } catch (e) {
      if (mounted) {
        final message = e.toString().contains('Exception: ')
            ? e.toString().split('Exception: ').last
            : e.toString();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('暫時無法新增航班: $message')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final flights = ref.watch(flightListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('航班資訊')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: '例: CI100, JL802',
                labelText: 'Flight Number',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _isLoading
                    ? const Padding(
                        padding: EdgeInsets.all(12.0),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : IconButton(
                        icon: const Icon(Icons.send),
                        onPressed: _searchFlight,
                      ),
              ),
              onSubmitted: (_) => _searchFlight(),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '我的航班 (即時資料來源：Aviationstack)',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: flights.isEmpty
                ? const Center(
                    child: Text(
                      '尚未加入任何航班',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: flights.length,
                    itemBuilder: (context, index) {
                      final flight = flights[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: Slidable(
                          key: ValueKey(flight.flightId),
                          endActionPane: ActionPane(
                            motion: const ScrollMotion(),
                            children: [
                              SlidableAction(
                                onPressed: (_) => ref
                                    .read(flightListProvider.notifier)
                                    .removeFlight(flight.flightId),
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                                icon: Icons.delete,
                                label: '刪除',
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ],
                          ),
                          child: FlightCard(flight: flight),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class FlightCard extends ConsumerWidget {
  final Flight flight;
  const FlightCard({super.key, required this.flight});

  Future<void> _uploadTicket(BuildContext context, WidgetRef ref) async {
    final picker = ImagePicker();
    final xFile = await picker.pickImage(source: ImageSource.gallery);
    if (xFile == null) return;

    try {
      final bytes = await xFile.readAsBytes();
      final compressedBytes = await FlutterImageCompress.compressWithList(
        bytes,
        minWidth: 800,
        quality: 80,
      );

      final storageRef = FirebaseStorage.instance.ref().child(
        'trips/${flight.tripId}/flights/${flight.flightId}_ticket.jpg',
      );

      final metadata = SettableMetadata(contentType: 'image/jpeg');
      await storageRef.putData(compressedBytes, metadata);
      final downloadUrl = await storageRef.getDownloadURL();

      ref
          .read(flightListProvider.notifier)
          .updateTicketImage(flight.flightId, downloadUrl);

      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('登機證上傳成功！')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('上傳失敗: $e')));
      }
    }
  }

  Future<void> _deleteTicket(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('刪除票券'),
        content: const Text('確定要刪除這張電子票券嗎？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('刪除'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref
          .read(flightListProvider.notifier)
          .updateTicketImage(flight.flightId, null);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('票券已刪除')));
      }
    }
  }

  void _showFullImage(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => _ImageZoomDialog(imageUrl: flight.ticketImage!),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateFormat = DateFormat('HH:mm');

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '✈️ ${flight.flightNumber}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${flight.departureAirport} → ${flight.arrivalAirport}',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Departure',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                    Text(
                      dateFormat.format(flight.departureTime),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
                const Icon(Icons.flight_takeoff, color: AppColors.textMuted),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'Arrival',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                    Text(
                      dateFormat.format(flight.arrivalTime),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Terminal: ${flight.terminal ?? '-'} (${flight.departureAirport})',
                ),
                Text('Gate: ${flight.gate ?? '-'}'),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Text(
                  'Status: ',
                  style: TextStyle(color: AppColors.textMuted),
                ),
                const Text(
                  'Scheduled',
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (flight.departureTime.isBefore(DateTime.now())) ...[
                  const Text(
                    ' • ',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                  const Text(
                    'Departed',
                    style: TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ],
            ),

            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '登機時間建議',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '機場抵達：${dateFormat.format(flight.departureTime.subtract(const Duration(hours: 2)))}\n'
                    '開始登機：${dateFormat.format(flight.departureTime.subtract(const Duration(minutes: 30)))}\n'
                    '登機截止：${dateFormat.format(flight.departureTime.subtract(const Duration(minutes: 10)))}',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            if (flight.ticketImage != null) ...[
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => _showFullImage(context),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    flight.ticketImage!,
                    width: double.infinity,
                    height: 150,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _uploadTicket(context, ref),
                      icon: const Icon(Icons.edit, size: 18),
                      label: const Text('修改'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _deleteTicket(context, ref),
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: const Text('刪除'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                      ),
                    ),
                  ),
                ],
              ),
            ] else ...[
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => _uploadTicket(context, ref),
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('上傳登機證 / 電子票券'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ImageZoomDialog extends StatefulWidget {
  final String imageUrl;
  const _ImageZoomDialog({required this.imageUrl});

  @override
  State<_ImageZoomDialog> createState() => _ImageZoomDialogState();
}

class _ImageZoomDialogState extends State<_ImageZoomDialog> {
  int _rotation = 0;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.black,
      insetPadding: EdgeInsets.zero,
      child: Stack(
        children: [
          Positioned.fill(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 4.0,
              child: RotatedBox(
                quarterTurns: _rotation,
                child: Center(
                  child: Image.network(widget.imageUrl, fit: BoxFit.contain),
                ),
              ),
            ),
          ),
          Positioned(
            top: 40,
            right: 20,
            child: Column(
              children: [
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 30),
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(height: 20),
                FloatingActionButton(
                  mini: true,
                  backgroundColor: Colors.white.withOpacity(0.3),
                  onPressed: () =>
                      setState(() => _rotation = (_rotation + 1) % 4),
                  child: const Icon(Icons.rotate_right, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
