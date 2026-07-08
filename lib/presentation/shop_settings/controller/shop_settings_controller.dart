import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:darzis/data/models/shop_settings_model.dart';
import 'package:darzis/data/providers/local_storage_service.dart';
import 'package:darzis/core/utils/app_notifier.dart';
import 'package:darzis/presentation/dashboard/controller/dashboard_controller.dart';

class ShopSettingsController extends GetxController {
  final LocalStorageService _storage = Get.find<LocalStorageService>();

  final formKey = GlobalKey<FormState>();

  final shopNameController = TextEditingController();
  final kameezPriceController = TextEditingController();
  final pantShirtPriceController = TextEditingController();
  final coatSuitPriceController = TextEditingController();
  final sherwaniPriceController = TextEditingController();

  late ShopSettingsModel _settings;

  @override
  void onInit() {
    super.onInit();
    _loadSettings();
  }

  void _loadSettings() {
    _settings = _storage.shopSettings;
    
    shopNameController.text = _settings.shopName;
    kameezPriceController.text = _settings.defaultKameezPrice.toStringAsFixed(0);
    pantShirtPriceController.text = _settings.defaultPantShirtPrice.toStringAsFixed(0);
    coatSuitPriceController.text = _settings.defaultCoatSuitPrice.toStringAsFixed(0);
    sherwaniPriceController.text = _settings.defaultSherwaniPrice.toStringAsFixed(0);
  }

  void saveSettings() {
    if (!formKey.currentState!.validate()) return;

    _settings.shopName = shopNameController.text.trim();
    _settings.defaultKameezPrice = double.tryParse(kameezPriceController.text) ?? 1200.0;
    _settings.defaultPantShirtPrice = double.tryParse(pantShirtPriceController.text) ?? 1500.0;
    _settings.defaultCoatSuitPrice = double.tryParse(coatSuitPriceController.text) ?? 2500.0;
    _settings.defaultSherwaniPrice = double.tryParse(sherwaniPriceController.text) ?? 3000.0;

    _settings.save();

    if (Get.isRegistered<DashboardController>()) {
      Get.find<DashboardController>().refreshAll();
    }

    Get.back();
    AppNotifier.success('Settings Saved', 'Global base pricing has been updated.');
  }

  @override
  void onClose() {
    shopNameController.dispose();
    kameezPriceController.dispose();
    pantShirtPriceController.dispose();
    coatSuitPriceController.dispose();
    sherwaniPriceController.dispose();
    super.onClose();
  }
}
