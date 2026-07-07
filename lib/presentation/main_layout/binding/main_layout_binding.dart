import 'package:get/get.dart';
import 'package:darzis/presentation/main_layout/controller/main_layout_controller.dart';
import 'package:darzis/presentation/dashboard/controller/dashboard_controller.dart';
import 'package:darzis/presentation/digital_register/controller/digital_register_controller.dart';
import 'package:darzis/presentation/delivery_calendar/controller/delivery_calendar_controller.dart';
import 'package:darzis/presentation/customer_list/controller/customer_list_controller.dart';

class MainLayoutBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MainLayoutController>(() => MainLayoutController());
    Get.lazyPut<DashboardController>(() => DashboardController());
    Get.lazyPut<DigitalRegisterController>(() => DigitalRegisterController());
    Get.lazyPut<DeliveryCalendarController>(() => DeliveryCalendarController());
    Get.lazyPut<CustomerListController>(() => CustomerListController());
  }
}
