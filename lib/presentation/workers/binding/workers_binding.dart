import 'package:get/get.dart';
import 'package:darzis/presentation/workers/controller/workers_controller.dart';

class WorkersBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<WorkersController>(() => WorkersController());
  }
}
