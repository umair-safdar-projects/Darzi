import 'dart:io';

import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:darzis/data/models/order_model.dart';
import 'package:darzis/data/models/customer_model.dart';
import 'package:darzis/data/models/measurement_model.dart';
import 'package:darzis/data/providers/local_storage_service.dart';
import 'package:darzis/data/services/image_compression_service.dart';
import 'package:collection/collection.dart';
import 'package:darzis/presentation/digital_register/controller/digital_register_controller.dart';
import 'package:darzis/core/utils/app_notifier.dart';

class OrderDetailController extends GetxController {
  final LocalStorageService _storage = Get.find<LocalStorageService>();
  final ImageCompressionService _compressionService = ImageCompressionService();
  final ImagePicker _picker = ImagePicker();

  late OrderModel order;
  var customer = Rxn<CustomerModel>();
  var measurements = Rxn<MeasurementModel>();

  var instructions = ''.obs;
  var photoPaths = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    order = Get.arguments as OrderModel;
    _loadData();
  }

  void _loadData() {
    customer.value = _storage.customersBox.values.firstWhereOrNull((c) => c.id == order.customerId);

    final customerMeasurements = _storage.measurementsBox.values
        .where((m) => m.customerId == order.customerId)
        .toList();
    if (customerMeasurements.isNotEmpty) {
      customerMeasurements.sort((a, b) {
        final aTime = a.lastUpdated ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bTime = b.lastUpdated ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bTime.compareTo(aTime);
      });
      measurements.value = customerMeasurements.first;
    } else {
      measurements.value = null;
    }

    instructions.value = order.instructions ?? '';
    photoPaths.value = order.photoPaths ?? [];
  }

  Future<void> saveInstructions(String text) async {
    instructions.value = text;
    order.instructions = text;
    await order.save();
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(source: source);
      if (pickedFile == null) return;

      final path = await _compressionService.compressAndSaveImage(pickedFile);
      if (path == null) return;

      photoPaths.add(path);
      order.photoPaths = photoPaths.toList();
      await order.save();
    } catch (e) {
      AppNotifier.error('Error', 'Failed to pick image: $e');
    }
  }

  Future<void> removePhoto(int index) async {
    try {
      final path = photoPaths[index];
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
      photoPaths.removeAt(index);
      order.photoPaths = photoPaths.isEmpty ? null : photoPaths.toList();
      await order.save();
    } catch (e) {
      AppNotifier.error('Error', 'Failed to remove image: $e');
    }
  }

  void refreshOrder() {
    order = _storage.ordersBox.values.firstWhereOrNull((o) => o.id == order.id) ?? order;
    _loadData();
    update();
  }

  Future<void> deleteOrder() async {
    final registerCtrl = Get.find<DigitalRegisterController>();
    await registerCtrl.deleteOrder(order.id);
    Get.back();
    AppNotifier.success('Success', 'Order deleted successfully');
  }
}
