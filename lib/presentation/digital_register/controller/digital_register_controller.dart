import 'dart:convert';
import 'dart:io';
import 'package:get/get.dart';
import 'package:collection/collection.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:darzis/core/routes/app_routes.dart';
import 'package:darzis/data/models/order_model.dart';
import 'package:darzis/data/models/customer_model.dart';
import 'package:darzis/data/models/measurement_model.dart';
import 'package:darzis/data/providers/local_storage_service.dart';
import 'package:darzis/presentation/widgets/whatsapp_template_sheet.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:darzis/presentation/widgets/collect_payment_sheet.dart';
import 'package:darzis/presentation/widgets/status_update_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:darzis/core/utils/app_notifier.dart';
import 'package:darzis/l10n/app_strings.dart';
import 'package:darzis/data/services/backup_csv_service.dart';
import 'package:darzis/data/services/notification_service.dart';
import 'package:darzis/data/services/home_widget_service.dart';
import 'package:darzis/presentation/customer_list/controller/customer_list_controller.dart';
import 'package:darzis/presentation/dashboard/controller/dashboard_controller.dart' as darzis_dashboard;

class DigitalRegisterController extends GetxController {
  final LocalStorageService _storageService = Get.find<LocalStorageService>();
  
  var ordersList = <OrderModel>[].obs;
  var filteredList = <OrderModel>[].obs;
  var currentFilter = 'ALL'.obs;

  @override
  void onInit() {
    super.onInit();
    fetchLocalOrders();
  }

  void fetchLocalOrders() {
    // Fetch from Hive database, explicitly excluding archived/delivered orders.
    var activeOrders = _storageService.ordersBox.values
        .where((o) => o.status.toLowerCase() != 'delivered')
        .toList();
    
    ordersList.value = activeOrders;
    
    filterRegister(currentFilter.value);
  }

  // --- Backup export / import ---

  Map<String, dynamic> _collectBackupJsonMap() {
    final customers = _storageService.customersBox.values.map((c) => {
          'id': c.id,
          'name': c.name,
          'phone': c.phone,
          'createdAt': c.createdAt?.toIso8601String(),
        }).toList();
    final orders = _storageService.ordersBox.values.map((o) => {
          'id': o.id,
          'orderNumber': o.orderNumber,
          'customerId': o.customerId,
          'status': o.status,
          'totalAmount': o.totalAmount,
          'advancePaid': o.advancePaid,
          'suitType': o.suitType,
          'bookingDate': o.bookingDate.toIso8601String(),
          'deliveryDate': o.deliveryDate?.toIso8601String(),
        }).toList();
    final measurements = _storageService.measurementsBox.values.map((m) => {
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
        }).toList();

    return {
      'customers': customers,
      'orders': orders,
      'measurements': measurements,
      'exportedAt': DateTime.now().toIso8601String(),
    };
  }

  Future<BackupFormat?> _pickExportFormat() async {
    return Get.dialog<BackupFormat>(
      AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(S.exportBackupTitle.tr),
        content: Text(S.exportFormatPrompt.tr),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: BackupFormat.json),
            child: Text(S.exportFormatJson.tr),
          ),
          TextButton(
            onPressed: () => Get.back(result: BackupFormat.csv),
            child: Text(S.exportFormatCsv.tr),
          ),
          TextButton(
            onPressed: () => Get.back(),
            child: Text(S.cancelBtn.tr),
          ),
        ],
      ),
    );
  }

  Future<int?> _pickExportDestination() async {
    return Get.dialog<int>(
      AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(S.exportBackupTitle.tr),
        content: Text(S.exportBackupContent.tr),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: 1),
            child: Text(S.saveToDevice.tr),
          ),
          TextButton(
            onPressed: () => Get.back(result: 2),
            child: Text(S.shareBtn.tr),
          ),
          TextButton(
            onPressed: () => Get.back(),
            child: Text(S.cancelBtn.tr),
          ),
        ],
      ),
    );
  }

  Future<void> _persistExportFiles({
    required int destination,
    required List<({String name, String content})> files,
  }) async {
    if (destination == 1) {
      if (Platform.isAndroid) {
        for (final file in files) {
          await File('/storage/emulated/0/Download/${file.name}').writeAsString(file.content);
        }
        AppNotifier.success(
          S.backupSaved.tr,
          files.length == 1
              ? S.backupSavedSingle.tr.replaceAll('@file', files.first.name)
              : S.backupSavedCsv.tr.replaceAll('@count', '${files.length}'),
          const Duration(seconds: 4),
        );
      } else {
        final dir = await getApplicationDocumentsDirectory();
        final xFiles = <XFile>[];
        for (final file in files) {
          final path = '${dir.path}/${file.name}';
          await File(path).writeAsString(file.content);
          xFiles.add(XFile(path));
        }
        await SharePlus.instance.share(
          ShareParams(files: xFiles, text: 'Darzis Backup'),
        );
        AppNotifier.success(S.backupGenerated.tr, S.backupGeneratedHint.tr, const Duration(seconds: 4));
      }
    } else if (destination == 2) {
      final dir = await getApplicationDocumentsDirectory();
      final xFiles = <XFile>[];
      for (final file in files) {
        final path = '${dir.path}/${file.name}';
        await File(path).writeAsString(file.content);
        xFiles.add(XFile(path));
      }
      await SharePlus.instance.share(
        ShareParams(files: xFiles, text: 'Darzis Backup'),
      );
    }
  }

  void exportBackup() async {
    try {
      final format = await _pickExportFormat();
      if (format == null) return;

      final destination = await _pickExportDestination();
      if (destination == null) return;

      final timestamp = DateTime.now().millisecondsSinceEpoch.toString();

      if (format == BackupFormat.json) {
        final jsonContent =
            const JsonEncoder.withIndent('  ').convert(_collectBackupJsonMap());
        await _persistExportFiles(
          destination: destination,
          files: [
            (name: 'darzis_backup_$timestamp.json', content: jsonContent),
          ],
        );
        return;
      }

      final customers = _storageService.customersBox.values.toList();
      final orders = _storageService.ordersBox.values.toList();
      final measurements = _storageService.measurementsBox.values.toList();
      final customerById = {for (final c in customers) c.id: c};

      await _persistExportFiles(
        destination: destination,
        files: [
          (
            name: 'darzis_customers_$timestamp.csv',
            content: BackupCsvService.buildCustomersCsv(customers),
          ),
          (
            name: 'darzis_orders_$timestamp.csv',
            content: BackupCsvService.buildOrdersCsv(orders, customerById),
          ),
          (
            name: 'darzis_measurements_$timestamp.csv',
            content: BackupCsvService.buildMeasurementsCsv(measurements, customerById),
          ),
        ],
      );
    } catch (e, stack) {
      debugPrint('[Export] Error: $e $stack');
      AppNotifier.error(S.exportFailed.tr, e.toString());
    }
  }

  Future<void> _importJsonBackup(Map<String, dynamic> data) async {
    await _storageService.customersBox.clear();
    await _storageService.ordersBox.clear();
    await _storageService.measurementsBox.clear();

    if (data['customers'] != null) {
      for (final cJson in data['customers']) {
        final customer = CustomerModel()
          ..id = cJson['id']
          ..name = cJson['name']
          ..phone = cJson['phone']
          ..createdAt =
              cJson['createdAt'] != null ? DateTime.parse(cJson['createdAt']) : DateTime.now()
          ..isSynced = false;
        _storageService.customersBox.add(customer);
      }
    }

    if (data['orders'] != null) {
      for (final oJson in data['orders']) {
        final order = OrderModel()
          ..id = oJson['id']
          ..orderNumber = oJson['orderNumber']
          ..customerId = oJson['customerId']
          ..status = oJson['status']
          ..totalAmount = (oJson['totalAmount'] as num).toDouble()
          ..advancePaid = (oJson['advancePaid'] as num).toDouble()
          ..suitType = oJson['suitType']
          ..bookingDate =
              oJson['bookingDate'] != null ? DateTime.parse(oJson['bookingDate']) : DateTime.now()
          ..deliveryDate =
              oJson['deliveryDate'] != null ? DateTime.parse(oJson['deliveryDate']) : null
          ..isSynced = false;
        _storageService.ordersBox.add(order);
      }
    }

    if (data['measurements'] != null) {
      for (final mJson in data['measurements']) {
        final measurement = MeasurementModel()
          ..id = mJson['id']
          ..customerId = mJson['customerId']
          ..customFields = mJson['customFields'] != null
              ? Map<String, String>.from(mJson['customFields'] as Map)
              : {}
          ..length = (mJson['length'] as num?)?.toDouble() ?? 0.0
          ..chest = (mJson['chest'] as num?)?.toDouble() ?? 0.0
          ..waist = (mJson['waist'] as num?)?.toDouble() ?? 0.0
          ..shoulder = (mJson['shoulder'] as num?)?.toDouble() ?? 0.0
          ..sleeves = (mJson['sleeves'] as num?)?.toDouble() ?? 0.0
          ..collar = (mJson['collar'] as num?)?.toDouble() ?? 0.0
          ..gheera = (mJson['gheera'] as num?)?.toDouble() ?? 0.0
          ..shalwarLength = (mJson['shalwarLength'] as num?)?.toDouble() ?? 0.0
          ..shalwarMori = (mJson['shalwarMori'] as num?)?.toDouble() ?? 0.0
          ..lastUpdated =
              mJson['lastUpdated'] != null ? DateTime.parse(mJson['lastUpdated']) : null
          ..isSynced = false;
        _storageService.measurementsBox.add(measurement);
      }
    }

    fetchLocalOrders();
    _refreshDashboard();
    CustomerListController.refreshIfRegistered();
    AppNotifier.success(S.importSuccess.tr, S.importJsonSuccessSub.tr);
  }

  Future<void> _importCsvCustomers(String content) async {
    final rows = BackupCsvService.parseCustomerRows(content);
    if (rows.isEmpty) {
      AppNotifier.error(S.importFailed.tr, S.importCsvEmpty.tr);
      return;
    }

    final result = BackupCsvService.mergeCustomersFromRows(
      rows,
      _storageService.customersBox.values,
    );

    for (final customer in result.newCustomers) {
      await _storageService.customersBox.put(customer.id, customer);
    }

    CustomerListController.refreshIfRegistered();

    AppNotifier.success(
      S.importCsvSuccess.tr,
      S.importCsvSuccessSub.tr
          .replaceAll('@added', '${result.added}')
          .replaceAll('@updated', '${result.updated}')
          .replaceAll('@skipped', '${result.skipped}'),
      const Duration(seconds: 4),
    );
  }

  void importBackup() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json', 'csv'],
      );

      if (result == null) return;

      final path = result.files.single.path;
      if (path == null) return;

      final file = File(path);
      final content = await file.readAsString();
      final isCsv = path.toLowerCase().endsWith('.csv');

      if (isCsv) {
        final confirm = await Get.dialog<bool>(
          AlertDialog(
            backgroundColor: AppColors.surface,
            title: Text(S.importCsvTitle.tr),
            content: Text(S.importCsvContent.tr),
            actions: [
              TextButton(onPressed: () => Get.back(result: false), child: Text(S.cancelBtn.tr)),
              TextButton(onPressed: () => Get.back(result: true), child: Text(S.importBtn.tr)),
            ],
          ),
        );
        if (confirm != true) return;
        await _importCsvCustomers(content);
        return;
      }

      final data = jsonDecode(content) as Map<String, dynamic>;
      final confirm = await Get.dialog<bool>(
        AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text(S.confirmImportTitle.tr),
          content: Text(S.confirmImportContent.tr),
          actions: [
            TextButton(onPressed: () => Get.back(result: false), child: Text(S.cancelBtn.tr)),
            TextButton(onPressed: () => Get.back(result: true), child: Text(S.importBtn.tr)),
          ],
        ),
      );
      if (confirm != true) return;
      await _importJsonBackup(data);
    } catch (e, stack) {
      debugPrint('[Import] Error: $e $stack');
      AppNotifier.error(S.importFailed.tr, e.toString());
    }
  }

  void exportLocalRegisterAsJson() => exportBackup();

  void importLocalRegisterFromJson() => importBackup();

  void filterRegister(String status) {
    currentFilter.value = status;
    if (status == 'ALL') {
      filteredList.value = ordersList;
    } else {
      filteredList.value = ordersList.where((order) => order.status.toUpperCase() == status).toList();
    }
  }

  /// Called externally (e.g. Dashboard tile tap) to pre-select a filter
  /// before the Register screen is pushed onto the stack.
  void setInitialFilter(String status) {
    fetchLocalOrders(); // ensure list is fresh
    currentFilter.value = status.toUpperCase();
    filterRegister(status.toUpperCase());
  }

  void searchQuery(String text) {
    if (text.isEmpty) {
      filterRegister(currentFilter.value);
      return;
    }
    
    final lower = text.toLowerCase();
    filteredList.value = ordersList.where((order) {
      final matchesStatus = currentFilter.value == 'ALL' || order.status.toUpperCase() == currentFilter.value;
      if (!matchesStatus) return false;

      final customer = _storageService.customersBox.values.firstWhereOrNull((c) => c.id == order.customerId);
      final customerName = customer?.name.toLowerCase() ?? '';
      final customerPhone = customer?.phone.toLowerCase() ?? '';
      
      return order.orderNumber.toLowerCase().contains(lower) || 
             customerName.contains(lower) || 
             customerPhone.contains(lower);
    }).toList();
  }

  Future<void> deleteOrder(String orderId) async {
    final orderObj = _storageService.ordersBox.values.firstWhereOrNull((o) => o.id == orderId);
    if (orderObj != null) {
      await orderObj.delete();
      fetchLocalOrders(); // Refresh list
      HomeWidgetService.syncFromStorage();
    }
  }


  // Helper for UI to display customer name
  CustomerModel? getCustomer(String customerId) {
    return _storageService.customersBox.values
        .firstWhereOrNull((c) => c.id == customerId);
  }

  Future<void> triggerWhatsAppIntent(OrderModel order) async {
    Get.bottomSheet(
      WhatsAppTemplateSheet(order: order),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void showStatusUpdateSheet(OrderModel order) {
    Get.bottomSheet(
      StatusUpdateBottomSheet(
        orderId: order.id,
        currentStatus: order.status,
        onStatusUpdate: (orderId, status) {
          updateOrderStatus(orderId, status);
          Get.back();
        },
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void markOrderFullyPaid(String orderId) {
    final order = _storageService.ordersBox.values.firstWhereOrNull((o) => o.id == orderId);
    if (order == null || order.balanceDue <= 0) return;

    order.advancePaid = order.totalAmount;
    order.save();

    final index = ordersList.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      ordersList[index] = order;
      filterRegister(currentFilter.value);
    }

    _refreshDashboard();
    AppNotifier.success(S.markPaidSuccess.tr, S.markPaidSuccessSub.tr);
  }

  void showCollectPaymentSheet(OrderModel order, {VoidCallback? onPaid}) {
    if (order.balanceDue <= 0) {
      AppNotifier.info(S.paymentSettled.tr, order.orderNumber);
      return;
    }
    Get.bottomSheet(
      CollectPaymentSheet(order: order, onPaid: onPaid),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void _refreshDashboard() {
    if (Get.isRegistered<darzis_dashboard.DashboardController>()) {
      Get.find<darzis_dashboard.DashboardController>().refreshAll();
    }
    HomeWidgetService.syncFromStorage();
  }

  void _promptPaymentOnDelivery(OrderModel order) {
    if (order.balanceDue <= 0) return;

    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          S.paymentOnDeliveryTitle.tr,
          style: const TextStyle(color: AppColors.textMain, fontWeight: FontWeight.w800),
        ),
        content: Text(
          S.paymentOnDeliverySub.tr.replaceAll(
            '@amount',
            order.balanceDue.toStringAsFixed(0),
          ),
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(S.paymentStillPending.tr, style: const TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              markOrderFullyPaid(order.id);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
            child: Text(S.markPaidBtn.tr, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void updateOrderStatus(String orderId, String newStatus) {
    final order = _storageService.ordersBox.values.firstWhereOrNull((o) => o.id == orderId);
    if (order != null) {
      order.status = newStatus;
      order.save();
      
      // Refresh local lists - archive if delivered
      if (newStatus.toLowerCase() == 'delivered') {
        ordersList.removeWhere((o) => o.id == orderId);
      } else {
        final index = ordersList.indexWhere((o) => o.id == orderId);
        if (index != -1) {
          ordersList[index] = order;
        }
      }
      filterRegister(currentFilter.value);
      
      AppNotifier.info('Status Updated', 'Order ${order.orderNumber} is now $newStatus');
      
      _refreshDashboard();

      final customer = _storageService.customersBox.values
          .firstWhereOrNull((c) => c.id == order.customerId);
      final customerName = customer?.name ?? 'Customer';
      final status = newStatus.toLowerCase();

      if (status == 'ready') {
        NotificationService.showReadyAlert(
          orderId: order.id,
          orderNumber: order.orderNumber,
          customerName: customerName,
        );
      } else if (status == 'overdue') {
        NotificationService.showOverdueAlert(
          orderId: order.id,
          orderNumber: order.orderNumber,
          customerName: customerName,
        );
      } else if (status == 'delivered') {
        NotificationService.cancelOrderNotification(order.id);
      }
      NotificationService.onOrdersChanged();

      if (status == 'delivered') {
        _promptPaymentOnDelivery(order);
      }
    }
  }

  void updateOrderDetails({
    required String orderId,
    required double totalAmount,
    required double advancePaid,
    DateTime? deliveryDate,
  }) {
    final order = _storageService.ordersBox.values.firstWhereOrNull((o) => o.id == orderId);
    if (order != null) {
      order.totalAmount = totalAmount;
      order.advancePaid = advancePaid;
      order.deliveryDate = deliveryDate;
      order.save();
      
      final index = ordersList.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        ordersList[index] = order;
        filterRegister(currentFilter.value);
      }
      NotificationService.onOrdersChanged();
      _refreshDashboard();
      AppNotifier.success('Order Updated', 'Financials and details saved.');
    }
  }

  void openCustomerProfile(String customerId) {
    Get.toNamed(
      AppRoutes.CUSTOMER_PROFILE,
      arguments: {'customerId': customerId},
    );
  }
}
