import 'package:get/get.dart';
import '../controller/customer_profile_controller.dart';
import 'package:darzis/data/services/image_compression_service.dart';

class CustomerProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ImageCompressionService>(() => ImageCompressionService());
    Get.lazyPut<CustomerProfileController>(() => CustomerProfileController());
  }
}
