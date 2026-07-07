import 'package:get/get.dart';
import 'package:darzis/data/providers/local_storage_service.dart';
import 'package:darzis/data/models/order_model.dart';

class DeliveryCalendarController extends GetxController {
  final LocalStorageService _storage = Get.find<LocalStorageService>();

  var selectedDay = DateTime.now().obs;
  var focusedMonth = DateTime.now().obs;
  /// Map from "YYYY-MM-DD" to list of orders due that day
  var ordersByDay = <String, List<OrderModel>>{}.obs;
  var selectedDayOrders = <OrderModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    buildCalendarData();
  }

  void buildCalendarData() {
    final map = <String, List<OrderModel>>{};
    for (final order in _storage.ordersBox.values) {
      if (order.deliveryDate != null && order.status.toLowerCase() != 'delivered') {
        final key = _dayKey(order.deliveryDate!);
        map.putIfAbsent(key, () => []).add(order);
      }
    }
    ordersByDay.value = map;
    // Update selected day orders
    selectedDayOrders.value = map[_dayKey(selectedDay.value)] ?? [];
  }

  void selectDay(DateTime day) {
    selectedDay.value = day;
    selectedDayOrders.value = ordersByDay[_dayKey(day)] ?? [];
  }

  void previousMonth() {
    final current = focusedMonth.value;
    focusedMonth.value = DateTime(current.year, current.month - 1);
  }

  void nextMonth() {
    final current = focusedMonth.value;
    focusedMonth.value = DateTime(current.year, current.month + 1);
  }

  bool hasOrders(DateTime day) => ordersByDay.containsKey(_dayKey(day));

  int orderCount(DateTime day) => (ordersByDay[_dayKey(day)] ?? []).length;

  static String _dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
