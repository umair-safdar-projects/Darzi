import 'package:get/get.dart';
import '../controller/digital_register_controller.dart';

class DigitalRegisterBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DigitalRegisterController>(() => DigitalRegisterController());
  }
}
