import 'package:get/get.dart';
import 'package:darzis/data/services/image_compression_service.dart';
import '../controller/measurement_wizard_controller.dart';

class MeasurementWizardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ImageCompressionService>(() => ImageCompressionService());
    Get.lazyPut<MeasurementWizardController>(() => MeasurementWizardController());
  }
}
