import 'package:get/get.dart';
import '../controller/whatsapp_templates_controller.dart';

class WhatsAppTemplatesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<WhatsAppTemplatesController>(() => WhatsAppTemplatesController());
  }
}
