import 'package:get/get.dart';
import '../controller/shop_settings_controller.dart';
import 'package:darzis/presentation/digital_register/controller/digital_register_controller.dart';

class ShopSettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ShopSettingsController>(() => ShopSettingsController());
    Get.lazyPut<DigitalRegisterController>(() => DigitalRegisterController());
  }
}
