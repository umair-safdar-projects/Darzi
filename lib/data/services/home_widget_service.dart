import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:home_widget/home_widget.dart';
import 'package:darzis/data/providers/local_storage_service.dart';

/// Syncs order summary counters to the native Android home screen widget.
class HomeWidgetService {
  HomeWidgetService._();

  static const androidWidgetName = 'OrderWidgetProvider';
  static const qualifiedAndroidWidgetName = 'com.example.darzis.OrderWidgetProvider';
  static const keyCutting = 'cutting_count';
  static const keyStitching = 'stitching_count';
  static const keyReady = 'ready_count';
  static const keyTotal = 'total_count';
  static const quickAddUri = 'darzis://quick-add';

  static Future<void> init() async {
    try {
      await syncFromStorage();
    } catch (e, st) {
      debugPrint('[HomeWidgetService] init failed: $e\n$st');
    }
  }

  /// Writes dashboard workload counters and triggers a widget refresh.
  static Future<void> updateOrderWidget({
    required int cutting,
    required int stitching,
    required int ready,
    required int total,
  }) async {
    await HomeWidget.saveWidgetData<int>(keyCutting, cutting);
    await HomeWidget.saveWidgetData<int>(keyStitching, stitching);
    await HomeWidget.saveWidgetData<int>(keyReady, ready);
    await HomeWidget.saveWidgetData<int>(keyTotal, total);
    await HomeWidget.updateWidget(
      qualifiedAndroidName: qualifiedAndroidWidgetName,
      androidName: androidWidgetName,
    );
  }

  /// Recomputes counters from Hive (same logic as dashboard) and pushes to widget.
  static Future<void> syncFromStorage() async {
    if (!Get.isRegistered<LocalStorageService>()) return;

    final storage = Get.find<LocalStorageService>();

    var cutting = 0;
    var stitching = 0;
    var trial = 0;
    var ready = 0;
    var overdue = 0;

    for (final order in storage.ordersBox.values) {
      switch (order.status.toLowerCase()) {
        case 'cutting':
          cutting++;
          break;
        case 'stitching':
          stitching++;
          break;
        case 'trial':
          trial++;
          break;
        case 'ready':
          ready++;
          break;
        case 'overdue':
          overdue++;
          break;
      }
    }

    final total = cutting + stitching + trial + ready + overdue;

    await updateOrderWidget(
      cutting: cutting,
      stitching: stitching,
      ready: ready,
      total: total,
    );
  }
}
