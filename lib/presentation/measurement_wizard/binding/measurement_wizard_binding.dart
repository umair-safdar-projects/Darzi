import 'package:get/get.dart';
import '../controller/measurement_wizard_controller.dart';

class MeasurementWizardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MeasurementWizardController>(() => MeasurementWizardController());
  }
}
