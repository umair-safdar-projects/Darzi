import 'package:get/get.dart';
import 'package:darzis/data/models/order_model.dart';
import 'package:darzis/data/providers/local_storage_service.dart';
import 'package:darzis/l10n/app_strings.dart';
import 'package:darzis/presentation/digital_register/controller/digital_register_controller.dart';
import 'package:darzis/presentation/widgets/advanced_export_dialog.dart';
import 'package:darzis/data/services/widget_action_service.dart';

class DashboardController extends GetxController {
  final LocalStorageService _storage = Get.find<LocalStorageService>();

  // ── Workload status counters ─────────────────────────────────────────────
  var cuttingCount = 0.obs;
  var stitchingCount = 0.obs;
  var trialCount = 0.obs;
  var readyCount = 0.obs;
  var overdueCount = 0.obs;
  
  int get totalCount => cuttingCount.value + stitchingCount.value + trialCount.value + readyCount.value + overdueCount.value;

  // ── Financial aggregates ─────────────────────────────────────────────────
  var totalReceived = 0.0.obs;
  var totalPending = 0.0.obs;

  // ── Stress meter (0–100 %) ───────────────────────────────────────────────
  /// Based on orders due within the next 7 days vs a shop cap of 20 orders.
  var stressMeterValue = 0.0.obs;

  // ── Today's Focus ──────────────────────────────────────────────────────────
  var todaysFocusOrders = <OrderModel>[].obs;
  var todayUrgentCount = 0.obs;

  // ── Monthly Revenue ────────────────────────────────────────────────────────
  var monthlyRevenue = <String, double>{}.obs;

  var shopDisplayName = ''.obs;

  @override
  void onInit() {
    super.onInit();
    refreshAll();
  }

  @override
  void onReady() {
    super.onReady();
    WidgetActionService.tryExecutePendingWidgetAction();
  }

  void refreshAll() {
    _loadShopDisplayName();
    _computeStatusCounts();
    _computeFinancials();
    _computeStressMeter();
    _computeTodaysFocus();
    _computeMonthlyRevenue();
  }

  // ─────────────────────────────────────────────────────────────────────────
  void _loadShopDisplayName() {
    final name = _storage.shopSettings.shopName.trim();
    shopDisplayName.value = name.isNotEmpty ? name : S.dashTitle.tr;
  }

  void _computeStatusCounts() {
    int cutting = 0, stitching = 0, trial = 0, ready = 0, overdue = 0;

    for (final order in _storage.ordersBox.values) {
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

    cuttingCount.value = cutting;
    stitchingCount.value = stitching;
    trialCount.value = trial;
    readyCount.value = ready;
    overdueCount.value = overdue;
  }

  void _computeFinancials() {
    double received = 0, pending = 0;
    for (final order in _storage.ordersBox.values) {
      received += order.advancePaid;
      pending += order.balanceDue;
    }
    totalReceived.value = received;
    totalPending.value = pending;
  }

  void _computeStressMeter() {
    const double shopCapacity = 50.0; // max monthly suit capacity
    final now = DateTime.now();
    final threeDaysLater = now.add(const Duration(days: 3));

    // Step 1: Exclude delivered orders — only active pending suits count.
    final activeOrders = _storage.ordersBox.values
        .where((o) => o.status.toLowerCase() != 'delivered')
        .toList();

    // Step 2: Zero stress if nothing is pending.
    if (activeOrders.isEmpty) {
      stressMeterValue.value = 0.0;
      return;
    }

    // Step 3 & 4: Calculate capacity with dynamic urgency multiplier
    double totalPct = 0.0;
    const double baseWeight = (1.0 / shopCapacity) * 100.0;

    for (final order in activeOrders) {
      bool isUrgent = order.deliveryDate != null &&
          order.deliveryDate!.isBefore(threeDaysLater) &&
          order.deliveryDate!.isAfter(now);
          
      if (isUrgent) {
        totalPct += (baseWeight * 2.0); // Double weight for urgent suits
      } else {
        totalPct += baseWeight;
      }
    }

    Future.delayed(const Duration(milliseconds: 350), () {
      stressMeterValue.value = totalPct.clamp(0.0, 100.0);
    });
  }

  void _computeTodaysFocus() {
    final now = DateTime.now();
    final threeDaysLater = now.add(const Duration(days: 3));

    // Orders due today or within 3 days, not delivered
    final urgent = _storage.ordersBox.values
        .where((o) =>
            o.status.toLowerCase() != 'delivered' &&
            o.deliveryDate != null &&
            o.deliveryDate!.isBefore(threeDaysLater))
        .toList();

    urgent.sort((a, b) => a.deliveryDate!.compareTo(b.deliveryDate!));
    todaysFocusOrders.value = urgent;
    todayUrgentCount.value = urgent.length;
  }

  void _computeMonthlyRevenue() {
    final map = <String, double>{};
    for (final order in _storage.ordersBox.values) {
      final d = order.bookingDate;
      final key = '${d.year}-${d.month.toString().padLeft(2, '0')}';
      map[key] = (map[key] ?? 0) + order.totalAmount;
    }
    monthlyRevenue.value = map;
  }

  void importDataBackup() {
    if (!Get.isRegistered<DigitalRegisterController>()) return;
    Get.find<DigitalRegisterController>().importBackup();
  }

  void openExportDialog() {
    showAdvancedExportDialog();
  }
}
