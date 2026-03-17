import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';

/// Compresses HEIC/WEBP images to JPEG before saving.
/// On web: returns null (compression not supported on web platform).
class CompressionService {
  static const _unsupportedFormats = ['heic', 'heif', 'webp'];

  static String ext(String name) {
    final dot = name.lastIndexOf('.');
    if (dot < 0) return '';
    return name.substring(dot + 1).toLowerCase();
  }

  /// Returns a compressed [XFile] if needed, original if already supported.
  /// Returns null on failure or unsupported-on-web (caller shows error).
  static Future<XFile?> processFile(XFile file) async {
    final ext = CompressionService.ext(
      file.name.isNotEmpty ? file.name : file.path,
    );

    if (_unsupportedFormats.contains(ext)) {
      if (kIsWeb) return null; // Signal: unsupported on web
      // Mobile: compress HEIC/WEBP → JPEG
      try {
        final dir = await getTemporaryDirectory();
        final outPath =
            '${dir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';
        final result = await FlutterImageCompress.compressAndGetFile(
          file.path,
          outPath,
          format: CompressFormat.jpeg,
          quality: 92,
        );
        if (result == null) return null;
        return XFile(result.path);
      } catch (_) {
        return null;
      }
    }

    return file; // Already supported format
  }
}
