import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:darzis/core/routes/app_routes.dart';
import 'package:darzis/presentation/dashboard/controller/dashboard_controller.dart';
import 'package:darzis/presentation/digital_register/controller/digital_register_controller.dart';
import 'package:darzis/presentation/widgets/advanced_export_dialog.dart';
import 'package:darzis/presentation/widgets/quick_entry_sheet.dart';

/// Deferred widget deep actions — captured at launch, executed when dashboard mounts.
class WidgetActionService {
  WidgetActionService._();

  static const _channel = MethodChannel('darzis/widget_action');

  static const quickAdd = 'quick_add';
  static const backupDialog = 'backup_dialog';
  static const importFlow = 'import_flow';

  /// Set from native intent at launch/resume; cleared when handled.
  static String? pendingWidgetAction;

  /// Reads the native widget_action extra and stores it for deferred execution.
  static Future<void> capturePendingWidgetAction() async {
    try {
      final action =
          await _channel.invokeMethod<String>('getLaunchWidgetAction');
      if (action != null && action.isNotEmpty) {
        pendingWidgetAction = action;
        debugPrint('[WidgetActionService] Pending widget action: $action');
      }
    } catch (e, st) {
      debugPrint('[WidgetActionService] capture failed: $e\n$st');
    }
  }

  /// Runs [pendingWidgetAction] once the main layout and navigator are stable.
  static void tryExecutePendingWidgetAction() {
    if (pendingWidgetAction == null) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final action = pendingWidgetAction;
      if (action == null) return;

      final context = Get.key.currentContext;
      if (context == null || !context.mounted) return;
      if (Get.currentRoute != AppRoutes.MAIN_LAYOUT) return;

      pendingWidgetAction = null;

      switch (action) {
        case quickAdd:
          Get.bottomSheet(
            const QuickEntrySheet(),
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
          );
          return;
        case backupDialog:
          showAdvancedExportDialog();
          return;
        case importFlow:
          if (Get.isRegistered<DashboardController>()) {
            Get.find<DashboardController>().importDataBackup();
          } else if (Get.isRegistered<DigitalRegisterController>()) {
            Get.find<DigitalRegisterController>().importBackup();
          }
          return;
        default:
          debugPrint('[WidgetActionService] Unknown action: $action');
      }
    });
  }
}
