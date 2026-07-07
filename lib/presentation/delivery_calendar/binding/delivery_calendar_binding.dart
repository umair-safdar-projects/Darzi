import 'package:get/get.dart';
import 'package:darzis/presentation/delivery_calendar/controller/delivery_calendar_controller.dart';

class DeliveryCalendarBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DeliveryCalendarController>(() => DeliveryCalendarController());
  }
}
