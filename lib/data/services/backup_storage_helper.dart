import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Shared save/share helpers for backup flows.
class BackupStorageHelper {
  BackupStorageHelper._();

  static Future<Directory> resolveSaveDirectory() async {
    if (Platform.isAndroid) {
      try {
        final downloads = await getDownloadsDirectory();
        if (downloads != null) {
          if (!await downloads.exists()) {
            await downloads.create(recursive: true);
          }
          return downloads;
        }
      } catch (e) {
        debugPrint('[BackupStorageHelper] getDownloadsDirectory failed: $e');
      }

      const legacyDownloads = '/storage/emulated/0/Download';
      final legacyDir = Directory(legacyDownloads);
      if (await legacyDir.exists()) return legacyDir;
    }

    return getApplicationDocumentsDirectory();
  }

  static Future<String> saveBytes({
    required String fileName,
    required List<int> bytes,
  }) async {
    final dir = await resolveSaveDirectory();
    final target = File('${dir.path}/$fileName');
    await target.writeAsBytes(bytes, flush: true);
    return target.path;
  }

  static Future<String> saveText({
    required String fileName,
    required String content,
  }) async {
    return saveBytes(fileName: fileName, bytes: utf8.encode(content));
  }

  static Future<void> shareFiles({
    required List<({String path, String? mimeType})> files,
    String? subject,
    String? text,
  }) async {
    await SharePlus.instance.share(
      ShareParams(
        files: files
            .map((f) => XFile(f.path, mimeType: f.mimeType))
            .toList(growable: false),
        subject: subject,
        text: text,
      ),
    );
  }
}
