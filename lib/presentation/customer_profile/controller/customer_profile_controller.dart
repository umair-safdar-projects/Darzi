import 'package:get/get.dart';
import 'package:darzis/data/models/customer_model.dart';
import 'package:darzis/data/models/order_model.dart';
import 'package:darzis/data/models/measurement_model.dart';
import 'package:darzis/data/providers/local_storage_service.dart';
import 'package:darzis/data/services/image_compression_service.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:darzis/core/routes/app_routes.dart';
import 'package:darzis/core/utils/phone_utils.dart';
import 'package:darzis/core/utils/app_notifier.dart';
import 'package:darzis/presentation/widgets/quick_entry_sheet.dart';


class CustomerProfileController extends GetxController {
  final LocalStorageService _storage = Get.find<LocalStorageService>();
  final ImageCompressionService _compressionService = Get.find<ImageCompressionService>();
  final ImagePicker _picker = ImagePicker();

  late String customerId;

  var customer = Rxn<CustomerModel>();
  var orders = <OrderModel>[].obs;
  var measurements = Rxn<MeasurementModel>();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args != null && args is Map && args['customerId'] != null) {
      customerId = args['customerId'] as String;
      _loadData();
    }
  }

  void refreshData() {
    _loadData();
    measurements.refresh();
  }

  void _loadData() {
    // 1. Load Customer Details
    final existingCustomer = _storage.customersBox.values
        .where((c) => c.id == customerId)
        .toList();
    if (existingCustomer.isNotEmpty) {
      customer.value = existingCustomer.first;
    }

    // 2. Load Active & Historical Orders for this customer
    final allOrders = _storage.ordersBox.values
        .where((o) => o.customerId == customerId)
        .toList();
    // Sort by booking date descending
    allOrders.sort((a, b) => b.bookingDate.compareTo(a.bookingDate));
    orders.value = allOrders;

    // 3. Load Latest Measurements
    final allMeasurements = _storage.measurementsBox.values
        .where((m) => m.customerId == customerId)
        .toList();
    if (allMeasurements.isNotEmpty) {
      allMeasurements.sort((a, b) {
        final aTime = a.lastUpdated ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bTime = b.lastUpdated ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bTime.compareTo(aTime);
      });
      measurements.value = allMeasurements.first;
    } else {
      measurements.value = null;
    }
  }

  Future<void> openWhatsApp() async {
    final phone = customer.value?.phone ?? '';
    if (phone.isEmpty) {
      AppNotifier.error('Error', 'No phone number available for this customer');
      return;
    }
    final formattedPhone = PhoneUtils.formatPakistaniNumber(phone);
    final url = Uri.parse("https://wa.me/$formattedPhone");
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      AppNotifier.error('Error', 'Could not open WhatsApp');
    }
  }

  Future<void> callPhone() async {
    final phone = customer.value?.phone ?? '';
    if (phone.isEmpty) {
      AppNotifier.error('Error', 'No phone number available for this customer');
      return;
    }
    final formattedPhone = PhoneUtils.formatPakistaniNumber(phone);
    final url = Uri.parse("tel:$formattedPhone");
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      AppNotifier.error('Error', 'Could not open Phone Dialler');
    }
  }

  Future<void> editMeasurements() async {
    await Get.toNamed(
      AppRoutes.MEASUREMENT_WIZARD,
      arguments: {'customerId': customerId, 'isEditing': true},
    );
    refreshData();
  }

  void cloneOrder(OrderModel pastOrder) {
    // Open QuickEntrySheet but we need to pass pre-filled data.
    // For now, QuickEntrySheet doesn't accept initial values via constructor,
    // so we'll just open it as is, or we can add initial values to QuickEntrySheet.
    // Let's pass arguments to QuickEntrySheet if it supports it, 
    // or just show the sheet. We'll update QuickEntrySheet to accept an optional clonedOrder.
    Get.bottomSheet(
      QuickEntrySheet(clonedOrder: pastOrder),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  Future<void> pickAndSaveAvatar() async {
    try {
      final XFile? photo = await _picker.pickImage(source: ImageSource.gallery);
      if (photo != null) {
        final path = await _compressionService.compressAndSaveImage(photo);
        if (path != null) {
          final c = customer.value;
          if (c != null) {
            c.profileImagePath = path;
            c.save();
            customer.value = c;
            customer.refresh();
            AppNotifier.success('Avatar Updated', 'Customer profile picture has been updated.');
          }
        }
      }
    } catch (e) {
      debugPrint('Error picking avatar: $e');
      AppNotifier.error('Error', 'Failed to update avatar');
    }
  }
}
