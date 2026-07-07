import 'package:get/get.dart';
import '../controller/voice_entry_controller.dart';

class VoiceEntryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<VoiceEntryController>(() => VoiceEntryController());
  }
}
