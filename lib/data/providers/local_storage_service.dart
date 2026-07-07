import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:darzis/data/models/customer_model.dart';
import 'package:darzis/data/models/order_model.dart';
import 'package:darzis/data/models/measurement_model.dart';
import 'package:darzis/data/models/worker_model.dart';
import 'package:darzis/data/models/shop_settings_model.dart';

class LocalStorageService extends GetxService {
  late Box<CustomerModel> customersBox;
  late Box<OrderModel> ordersBox;
  late Box<MeasurementModel> measurementsBox;
  late Box<WorkerModel> workersBox;
  late Box<dynamic> settingsBox;       // Key-value: auth token, tailor_id
  late Box<ShopSettingsModel> shopSettingsBox; // Shop config & pricing

  Future<LocalStorageService> init() async {
    await Hive.initFlutter();

    // Register Adapters
    Hive.registerAdapter(CustomerModelAdapter());
    Hive.registerAdapter(OrderModelAdapter());
    Hive.registerAdapter(MeasurementModelAdapter());
    Hive.registerAdapter(WorkerModelAdapter());
    Hive.registerAdapter(ShopSettingsModelAdapter());

    // Open Boxes with automatic schema-migration safety net
    customersBox = await _safeOpenBox<CustomerModel>('customers');
    ordersBox = await _safeOpenBox<OrderModel>('orders');
    measurementsBox = await _safeOpenBox<MeasurementModel>('measurements');
    workersBox = await _safeOpenBox<WorkerModel>('workers');
    settingsBox = await _safeOpenBox<dynamic>('settings');
    shopSettingsBox = await _safeOpenBox<ShopSettingsModel>('shop_settings');

    // Seed default settings if first launch
    if (shopSettingsBox.isEmpty) {
      shopSettingsBox.add(ShopSettingsModel()
        ..id = 'default'
        ..shopName = 'Meri Dukaan'
        ..defaultKameezPrice = 1200.0
        ..defaultPantShirtPrice = 1500.0
        ..defaultSherwaniPrice = 3000.0
        ..defaultCoatSuitPrice = 2500.0);
    }

    if (settingsBox.get('tailor_id') == null) {
      await settingsBox.put('tailor_id', 'local_shop');
    }

    return this;
  }

  // ── Convenience getters ──────────────────────────────────────────────────
  String? get tailorId => settingsBox.get('tailor_id') as String?;
  bool get isLoggedIn => true;

  bool get hasSeenOnboarding => settingsBox.get('has_seen_onboarding') == true;

  Future<void> markOnboardingSeen() => settingsBox.put('has_seen_onboarding', true);
  Future<void> saveTailorId(String id) => settingsBox.put('tailor_id', id);

  String get lastWorkerPhone => settingsBox.get('last_worker_phone') as String? ?? '';

  Future<void> setLastWorkerPhone(String phone) =>
      settingsBox.put('last_worker_phone', phone);

  ShopSettingsModel get shopSettings => shopSettingsBox.values.first;

  /// Opens a Hive box safely. If the box file is corrupted or has an
  /// incompatible schema (type cast errors), it deletes the old file and
  /// opens a fresh empty box instead of crashing the app.
  Future<Box<T>> _safeOpenBox<T>(String boxName) async {
    try {
      return await Hive.openBox<T>(boxName);
    } catch (e) {
      debugPrint('[Hive] Failed to open box "$boxName", wiping and recreating. Error: $e');
      await Hive.deleteBoxFromDisk(boxName);
      return await Hive.openBox<T>(boxName);
    }
  }
}
