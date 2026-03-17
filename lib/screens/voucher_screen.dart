import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/voucher_model.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../services/compression_service.dart';
import '../theme/app_theme.dart';
import '../providers/voucher_provider.dart';
import '../providers/auth_provider.dart';
import '../repositories/mock_repository.dart';
import '../models/user_model.dart';
import 'package:http/http.dart' as http;
import 'package:screen_brightness/screen_brightness.dart';
import '../providers/user_provider.dart';

class VoucherScreen extends ConsumerWidget {
  const VoucherScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vouchers = ref.watch(voucherProvider);
    final usersAsync = ref.watch(allUsersProvider);
    final users = usersAsync.value ?? [];

    return Scaffold(
      appBar: AppBar(title: const Text('憑證')),
      body: vouchers.when(
        data: (list) => list.isEmpty
            ? const Center(
                child: Text(
                  '尚未上傳任何憑證',
                  style: TextStyle(color: AppColors.textMuted),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.only(bottom: 88, top: 16),
                itemCount: list.length,
                itemBuilder: (ctx, i) {
                  final v = list[i];
                  final uploader = users.isEmpty
                      ? User(id: v.uploadedById, name: '載入中...')
                      : users.firstWhere(
                          (u) => u.id == v.uploadedById,
                          orElse: () => users.first,
                        );
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Slidable(
                        key: ValueKey(v.id),
                        endActionPane: ActionPane(
                          motion: const ScrollMotion(),
                          extentRatio: 0.4,
                          children: [
                            SlidableAction(
                              onPressed: (_) => _showEditSheet(context, ref, v),
                              backgroundColor: Colors.blue.shade100,
                              foregroundColor: Colors.blue.shade700,
                              icon: Icons.edit_outlined,
                              label: '編輯',
                            ),
                            SlidableAction(
                              onPressed: (_) => _confirmDelete(context, ref, v),
                              backgroundColor: AppColors.accent.withOpacity(
                                0.1,
                              ),
                              foregroundColor: AppColors.accent,
                              icon: Icons.delete_outline,
                              label: '刪除',
                            ),
                          ],
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.surfaceCard,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.textPrimary.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            leading: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                _getIconForFileType(v.fileType),
                                color: AppColors.primary,
                              ),
                            ),
                            title: Text(
                              v.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              "${v.fileType.toUpperCase()} • ${uploader.name} • ${DateFormat('MM/dd HH:mm').format(v.uploadedAt)}",
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: AppColors.textSecondary,
                            ),
                            onTap: () async {
                              if (v.cloudUrl != null &&
                                  v.cloudUrl!.isNotEmpty) {
                                // 直接在 App 內預覽 (因 Web CORS 限制，預先的 http.head 檢查會失效並被當作錯誤)
                                _showVoucherPreview(ctx, v);
                              } else {
                                ScaffoldMessenger.of(ctx).showSnackBar(
                                  const SnackBar(content: Text('憑證正在上傳中或無效')),
                                );
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'voucher_fab',
        onPressed: () => _showAddSheet(context, ref),
        child: const Icon(Icons.upload_file_rounded, size: 28),
      ),
    );
  }

  void _showAddSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _VoucherFormSheet(
        onSave: (v, bytes, fileName) async {
          try {
            await ref.read(voucherProvider.notifier).add(v, bytes, fileName);
            if (context.mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('憑證上傳成功！')));
            }
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('上傳失敗: $e')));
            }
          }
        },
        currentUserId: ref.read(authProvider)?.id ?? 'Jenny',
      ),
    );
  }

  void _showEditSheet(BuildContext context, WidgetRef ref, Voucher v) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _VoucherFormSheet(
        existing: v,
        onSave: (updated, bytes, fileName) async {
          try {
            // Edit doesn't support changing file yet, but if it did, we'd pass bytes here
            // For now updateItem only saves metadata
            await ref.read(voucherProvider.notifier).updateItem(updated);
            if (context.mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('更新成功！')));
            }
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('更新失敗: $e')));
            }
          }
        },
        currentUserId: ref.read(authProvider)?.id ?? 'Jenny',
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, Voucher v) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('刪除憑證'),
        content: Text('確定要刪除「${v.title}」嗎？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              '取消',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
            onPressed: () {
              ref.read(voucherProvider.notifier).remove(v.id);
              Navigator.pop(ctx);
            },
            child: const Text('刪除', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  IconData _getIconForFileType(String fileType) {
    switch (fileType.toLowerCase()) {
      case 'pdf':
        return Icons.picture_as_pdf_rounded;
      case 'image':
        return Icons.image_rounded;
      default:
        return Icons.insert_drive_file_rounded;
    }
  }

  void _showVoucherPreview(BuildContext context, Voucher v) async {
    // Attempt to set screen brightness to max
    double? originalBrightness;
    try {
      originalBrightness = await ScreenBrightness().current;
      await ScreenBrightness().setScreenBrightness(1.0);
    } catch (e) {
      // Ignored: Web doesn't support brightness control
      debugPrint('Screen brightness control failed: $e');
    }

    if (!context.mounted) return;

    if (v.fileType.toLowerCase() == 'pdf') {
      // For PDF, we fallback to launching the URL in an in-app browser view
      try {
        final url = Uri.parse(v.cloudUrl!);
        await launchUrl(url, mode: LaunchMode.inAppBrowserView);
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('無法預覽 PDF')));
        }
      }
      // Reset brightness after launch
      try {
        if (originalBrightness != null) {
          await ScreenBrightness().setScreenBrightness(originalBrightness);
        }
      } catch (_) {}
    } else {
      // Image Preview
      showGeneralDialog(
        context: context,
        barrierColor: Colors.black,
        barrierDismissible: false,
        transitionDuration: const Duration(milliseconds: 250),
        pageBuilder: (ctx, anim1, anim2) {
          return Scaffold(
            backgroundColor: Colors.black,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              iconTheme: const IconThemeData(color: Colors.white),
              elevation: 0,
              actions: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            body: Center(
              child: InteractiveViewer(
                panEnabled: true,
                minScale: 1.0,
                maxScale: 4.0,
                child: Image.network(
                  v.cloudUrl!,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Center(
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                            : null,
                        color: Colors.white,
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.broken_image,
                    color: Colors.white,
                    size: 64,
                  ),
                ),
              ),
            ),
          );
        },
      ).then((_) async {
        // Reset brightness when dialog is closed
        try {
          if (originalBrightness != null) {
            await ScreenBrightness().setScreenBrightness(originalBrightness);
          }
        } catch (_) {}
      });
    }
  }
}

// ── Voucher Form Sheet ──────────────────────────────────────────
class _VoucherFormSheet extends StatefulWidget {
  final Voucher? existing;
  final void Function(Voucher, Uint8List?, String?) onSave;
  final String currentUserId;
  const _VoucherFormSheet({
    this.existing,
    required this.onSave,
    required this.currentUserId,
  });

  @override
  State<_VoucherFormSheet> createState() => _VoucherFormSheetState();
}

class _VoucherFormSheetState extends State<_VoucherFormSheet> {
  late final TextEditingController _titleCtrl;
  late String _fileType;

  // Task 5.1: file picker state
  XFile? _pickedFile;
  bool _isUploading = false;
  bool _compressionFailed = false;
  String? _pickedFileName;
  bool _titleError = false;

  final _picker = FilePicker.platform;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.existing?.title ?? '');
    _fileType = widget.existing?.fileType ?? 'PDF';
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
                  widget.existing == null ? '上傳憑證' : '編輯憑證',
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
              style: _titleError
                  ? const TextStyle(color: AppColors.accent)
                  : null,
              decoration: InputDecoration(
                labelText: '憑證名稱 *',
                labelStyle: _titleError
                    ? const TextStyle(color: AppColors.accent)
                    : null,
                hintText: _titleError ? '請輸入憑證名稱！' : '例：東京鐵塔門票',
                hintStyle: _titleError
                    ? const TextStyle(color: AppColors.accent)
                    : null,
                enabledBorder: _titleError
                    ? const UnderlineInputBorder(
                        borderSide: BorderSide(color: AppColors.accent),
                      )
                    : null,
                focusedBorder: _titleError
                    ? const UnderlineInputBorder(
                        borderSide: BorderSide(
                          color: AppColors.accent,
                          width: 2,
                        ),
                      )
                    : null,
                errorText: _titleError ? '憑證名稱不能為空' : null,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              '檔案格式',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _ftChip('PDF'),
                const SizedBox(width: 8),
                _ftChip('IMAGE'),
              ],
            ),
            const SizedBox(height: 16),
            // ── Task 5.1: File picker button ──
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _isUploading ? null : _pickFile,
                icon: _isUploading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      )
                    : const Icon(
                        Icons.attach_file_rounded,
                        color: AppColors.primary,
                      ),
                label: Text(
                  _isUploading ? '轉換中…' : (_pickedFileName ?? '選擇檔案'),
                  style: const TextStyle(color: AppColors.primary),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50),
                  ),
                ),
              ),
            ),
            if (_compressionFailed) ...[
              const SizedBox(height: 6),
              const Text(
                '⚠️ 格式轉換失敗，請重新選擇或改用 JPEG/PNG 格式',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (kIsWeb && _pickedFile != null && !_compressionFailed) ...[
              const SizedBox(height: 6),
              const Text(
                '⚠️ Web 不支援 HEIC/WEBP 自動轉換，建議使用 JPEG/PNG',
                style: TextStyle(fontSize: 11, color: AppColors.accent),
              ),
            ],
            const SizedBox(height: 12),
            // Info / existing file hint
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.divider),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 14,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.existing != null
                          ? '已上傳：${widget.existing!.title}（${widget.existing!.fileType}）'
                          : 'HEIC/WEBP 將自動轉換為 JPEG（行動裝置）',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _pickFile() async {
    final result = await _picker.pickFiles(type: FileType.media);
    if (result == null || result.files.isEmpty) return;

    final file = result.files.first;
    final xFile = file.path != null
        ? XFile(file.path!, name: file.name)
        : XFile.fromData(file.bytes!, name: file.name);

    setState(() {
      _pickedFileName = xFile.name;
      _isUploading = false;
      _compressionFailed = false;
    });

    final ext = CompressionService.ext(xFile.name);
    final needsConvert = ['heic', 'heif', 'webp'].contains(ext);

    if (needsConvert) {
      if (kIsWeb) {
        // Web: warn but allow proceeding (no local compression possible)
        setState(() => _pickedFile = xFile);
        return;
      }
      setState(() => _isUploading = true);
      final compressedFile = await CompressionService.processFile(xFile);
      if (!mounted) return;
      if (compressedFile == null) {
        setState(() {
          _isUploading = false;
          _compressionFailed = true;
        });
        return;
      }
      setState(() {
        _pickedFile = compressedFile;
        _isUploading = false;
        _pickedFileName = '${_pickedFileName!.split('.').first}.jpg (已轉換)';
      });
    } else {
      setState(() => _pickedFile = xFile);
    }
  }

  Widget _ftChip(String label) {
    final sel = _fileType == label;
    return GestureDetector(
      onTap: () => setState(() => _fileType = label),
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

  Future<void> _save() async {
    if (_titleCtrl.text.trim().isEmpty) {
      setState(() => _titleError = true);
      return;
    }
    if (_compressionFailed) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('格式轉換失敗，請重新選擇檔案')));
      return;
    }

    Uint8List? bytes;
    if (_pickedFile != null) {
      bytes = await _pickedFile!.readAsBytes();
    }

    if (widget.existing != null) {
      widget.onSave(
        widget.existing!.copyWith(
          title: _titleCtrl.text.trim(),
          fileType: _fileType,
        ),
        bytes,
        _pickedFile?.name,
      );
    } else {
      widget.onSave(
        Voucher(
          id: 'v_new_${DateTime.now().millisecondsSinceEpoch}',
          tripId: 'trip-001',
          title: _titleCtrl.text.trim(),
          fileType: _fileType,
          localStoragePath: _pickedFile?.path ?? '',
          uploadedById: widget.currentUserId,
          uploadedAt: DateTime.now(),
        ),
        bytes,
        _pickedFile?.name,
      );
    }
    if (mounted) Navigator.pop(context);
  }
}
