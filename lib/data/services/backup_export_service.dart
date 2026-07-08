import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:darzis/core/utils/app_notifier.dart';
import 'package:darzis/data/providers/local_storage_service.dart';
import 'package:darzis/data/services/backup_csv_service.dart';
import 'package:darzis/data/services/backup_storage_helper.dart';
import 'package:darzis/l10n/app_strings.dart';

enum AdvancedExportFormat { json, excel }

enum AdvancedExportDestination { saveToDevice, share }

/// Orchestrates structured exports (JSON / Excel-compatible CSV) for the dashboard dialog.
class BackupExportService {
  BackupExportService._();

  static Future<bool> runExport({
    required AdvancedExportFormat format,
    required AdvancedExportDestination destination,
  }) async {
    try {
      if (!Get.isRegistered<LocalStorageService>()) {
        AppNotifier.error(S.exportFailed.tr, S.backupStorageNotReady.tr);
        return false;
      }

      switch (format) {
        case AdvancedExportFormat.json:
          return await _exportJson(destination);
        case AdvancedExportFormat.excel:
          return await _exportExcel(destination);
      }
    } catch (e, stack) {
      debugPrint('[BackupExportService] runExport failed: $e\n$stack');
      AppNotifier.error(S.exportFailed.tr, e.toString());
      return false;
    }
  }

  static Future<bool> _exportJson(AdvancedExportDestination destination) async {
    final jsonContent =
        const JsonEncoder.withIndent('  ').convert(_collectBackupJsonMap());
    return _persistExportFiles(
      destination: destination,
      files: [
        (
          name: BackupCsvService.exportFileName(kind: 'backup', extension: 'json'),
          content: jsonContent,
        ),
      ],
    );
  }

  static Future<bool> _exportExcel(AdvancedExportDestination destination) async {
    final storage = Get.find<LocalStorageService>();
    final customers = storage.customersBox.values.toList();
    final orders = storage.ordersBox.values.toList();
    final measurements = storage.measurementsBox.values.toList();
    final customerById = {for (final c in customers) c.id: c};

    return _persistExportFiles(
      destination: destination,
      files: [
        (
          name: BackupCsvService.exportFileName(kind: 'shop', extension: 'csv'),
          content: BackupCsvService.buildCombinedShopCsv(
            customers: customers,
            orders: orders,
            measurements: measurements,
            customerById: customerById,
          ),
        ),
      ],
    );
  }

  static Map<String, dynamic> _collectBackupJsonMap() {
    final storage = Get.find<LocalStorageService>();
    final customers = storage.customersBox.values
        .map((c) => {
              'id': c.id,
              'name': c.name,
              'phone': c.phone,
              'createdAt': c.createdAt?.toIso8601String(),
            })
        .toList();
    final orders = storage.ordersBox.values
        .map((o) => {
              'id': o.id,
              'orderNumber': o.orderNumber,
              'customerId': o.customerId,
              'status': o.status,
              'totalAmount': o.totalAmount,
              'advancePaid': o.advancePaid,
              'suitType': o.suitType,
              'bookingDate': o.bookingDate.toIso8601String(),
              'deliveryDate': o.deliveryDate?.toIso8601String(),
            })
        .toList();
    final measurements = storage.measurementsBox.values
        .map((m) => {
              'id': m.id,
              'customerId': m.customerId,
              'customFields': m.customFields,
              'length': m.length,
              'chest': m.chest,
              'waist': m.waist,
              'shoulder': m.shoulder,
              'sleeves': m.sleeves,
              'collar': m.collar,
              'gheera': m.gheera,
              'shalwarLength': m.shalwarLength,
              'shalwarMori': m.shalwarMori,
              'lastUpdated': m.lastUpdated?.toIso8601String(),
            })
        .toList();

    return {
      'customers': customers,
      'orders': orders,
      'measurements': measurements,
      'exportedAt': DateTime.now().toIso8601String(),
    };
  }

  static Future<bool> _persistExportFiles({
    required AdvancedExportDestination destination,
    required List<({String name, String content})> files,
  }) async {
    if (destination == AdvancedExportDestination.saveToDevice) {
      if (Platform.isIOS) {
        final dir = await getApplicationDocumentsDirectory();
        final xFiles = <({String path, String? mimeType})>[];
        for (final file in files) {
          final path = '${dir.path}/${file.name}';
          await File(path).writeAsString(file.content);
          xFiles.add((path: path, mimeType: _mimeForName(file.name)));
        }
        await BackupStorageHelper.shareFiles(
          files: xFiles,
          text: 'Darzis Backup',
        );
        AppNotifier.success(
          S.backupGenerated.tr,
          S.backupGeneratedHint.tr,
          const Duration(seconds: 4),
        );
        return true;
      }

      for (final file in files) {
        await BackupStorageHelper.saveText(
          fileName: file.name,
          content: file.content,
        );
      }
      AppNotifier.success(
        S.backupSaved.tr,
        files.length == 1
            ? S.backupSavedSingle.tr.replaceAll('@file', files.first.name)
            : S.backupSavedCsv.tr.replaceAll('@count', '${files.length}'),
        const Duration(seconds: 4),
      );
      return true;
    }

    final dir = await getTemporaryDirectory();
    final xFiles = <({String path, String? mimeType})>[];
    for (final file in files) {
      final path = '${dir.path}/${file.name}';
      await File(path).writeAsString(file.content);
      xFiles.add((path: path, mimeType: _mimeForName(file.name)));
    }
    await BackupStorageHelper.shareFiles(
      files: xFiles,
      text: 'Darzis Backup',
    );
    AppNotifier.success(S.exportShareStarted.tr, S.exportShareStartedSub.tr);
    return true;
  }

  static String? _mimeForName(String name) {
    if (name.endsWith('.json')) return 'application/json';
    if (name.endsWith('.csv')) return 'text/csv';
    return null;
  }
}
