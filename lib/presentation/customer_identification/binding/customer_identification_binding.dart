import 'package:get/get.dart';
import '../controller/customer_identification_controller.dart';

class CustomerIdentificationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CustomerIdentificationController>(
      () => CustomerIdentificationController(),
    );
  }
}
