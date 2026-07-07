import 'package:collection/collection.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:flutter/material.dart';
import 'package:darzis/data/models/order_model.dart';
import 'package:darzis/data/providers/local_storage_service.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:get/get.dart';

class NotificationService {
  NotificationService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const _channelId = 'darzis_main';
  static const _channelName = 'Darzis Alerts';
  static const _dailySummaryId = 0;

  static Future<void> init() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Karachi'));

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(initSettings);

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: 'Daily work summary and order alerts',
        importance: Importance.high,
      ),
    );

    await androidPlugin?.requestNotificationsPermission();
    await androidPlugin?.requestExactAlarmsPermission();
  }

  /// Reschedule daily summary, delivery-day reminders, and check overdue orders.
  static Future<void> refreshAll() async {
    try {
      await scheduleDailyMorningSummary();
      await _rescheduleDeliveryReminders();
      await checkOverdueOrders();
    } catch (e, st) {
      debugPrint('[NotificationService] refreshAll failed: $e\n$st');
    }
  }

  /// Call after orders are created or updated.
  static Future<void> onOrdersChanged() => refreshAll();

  /// Daily 8 AM summary: "Aaj X deliveries hain"
  static Future<void> scheduleDailyMorningSummary() async {
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: 'Daily work summary for the tailor',
      importance: Importance.high,
      priority: Priority.high,
      styleInformation: BigTextStyleInformation(''),
    );

    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      8,
    );
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      _dailySummaryId,
      'Darzis — Subh Bakhair! ☀️',
      _buildMorningSummaryBody(),
      scheduledDate,
      const NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static String _buildMorningSummaryBody() {
    try {
      final storage = Get.find<LocalStorageService>();
      final now = DateTime.now();
      final threeDaysLater = now.add(const Duration(days: 3));
      final urgentCount = storage.ordersBox.values
          .where((o) =>
              o.status.toLowerCase() != 'delivered' &&
              o.deliveryDate != null &&
              o.deliveryDate!.isBefore(threeDaysLater))
          .length;

      if (urgentCount == 0) {
        return 'Aaj koi urgent order nahi. Phursat se kaam karein! 😊';
      }
      return 'Aaj $urgentCount ${urgentCount == 1 ? 'order' : 'orders'} urgent hain. Register khol kar dekhein.';
    } catch (_) {
      return 'Apna register check karein.';
    }
  }

  /// On app open / resume: notify once per order per day when delivery date has passed.
  static Future<void> checkOverdueOrders() async {
    try {
      final storage = Get.find<LocalStorageService>();
      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      final todayKey = todayStart.toIso8601String().substring(0, 10);

      final lastCheckDate = storage.settingsBox.get('overdue_notify_date') as String?;
      final notifiedRaw = storage.settingsBox.get('overdue_notified_ids');
      final notifiedToday = <String>{};

      if (lastCheckDate == todayKey && notifiedRaw is List) {
        notifiedToday.addAll(notifiedRaw.cast<String>());
      } else {
        await storage.settingsBox.put('overdue_notify_date', todayKey);
        await storage.settingsBox.put('overdue_notified_ids', <String>[]);
      }

      for (final order in storage.ordersBox.values) {
        final status = order.status.toLowerCase();
        if (status == 'delivered' || status == 'ready') continue;
        if (order.deliveryDate == null) continue;

        final deliveryDay = DateTime(
          order.deliveryDate!.year,
          order.deliveryDate!.month,
          order.deliveryDate!.day,
        );
        if (deliveryDay.isAfter(todayStart)) continue;
        if (notifiedToday.contains(order.id)) continue;

        final customer = storage.customersBox.values
            .firstWhereOrNull((c) => c.id == order.customerId);

        await showOverdueAlert(
          orderId: order.id,
          orderNumber: order.orderNumber,
          customerName: customer?.name ?? 'Customer',
        );
        notifiedToday.add(order.id);
      }

      await storage.settingsBox.put('overdue_notified_ids', notifiedToday.toList());
    } catch (e, st) {
      debugPrint('[NotificationService] checkOverdueOrders failed: $e\n$st');
    }
  }

  static Future<void> _rescheduleDeliveryReminders() async {
    try {
      final storage = Get.find<LocalStorageService>();
      for (final order in storage.ordersBox.values) {
        final customer = storage.customersBox.values
            .firstWhereOrNull((c) => c.id == order.customerId);
        await _scheduleOrderDeliveryReminder(
          order,
          customer?.name ?? 'Customer',
        );
      }
    } catch (e, st) {
      debugPrint('[NotificationService] delivery reminders failed: $e\n$st');
    }
  }

  static int _deliveryReminderId(String orderId) => orderId.hashCode + 2;

  static Future<void> _scheduleOrderDeliveryReminder(
    OrderModel order,
    String customerName,
  ) async {
    final reminderId = _deliveryReminderId(order.id);
    final status = order.status.toLowerCase();

    if (order.deliveryDate == null || status == 'delivered') {
      await _plugin.cancel(reminderId);
      return;
    }

    final d = order.deliveryDate!;
    final scheduledDate = tz.TZDateTime(tz.local, d.year, d.month, d.day, 8);
    final now = tz.TZDateTime.now(tz.local);

    if (scheduledDate.isBefore(now)) {
      await _plugin.cancel(reminderId);
      return;
    }

    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: 'Delivery day reminder',
      importance: Importance.high,
      priority: Priority.high,
    );

    await _plugin.zonedSchedule(
      reminderId,
      '📅 Delivery Aaj — ${order.orderNumber}',
      '$customerName ka suit aaj deliver karna hai!',
      scheduledDate,
      const NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Fires immediately when an order goes overdue
  static Future<void> showOverdueAlert({
    required String orderId,
    required String orderNumber,
    required String customerName,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: 'Order overdue alert',
      importance: Importance.max,
      priority: Priority.max,
      color: AppColors.danger,
    );
    await _plugin.show(
      orderId.hashCode,
      '🔴 Order Overdue — $orderNumber',
      '$customerName ka suit aaj deliver hona tha!',
      const NotificationDetails(android: androidDetails),
    );
  }

  /// Fires immediately when an order is marked Ready
  static Future<void> showReadyAlert({
    required String orderId,
    required String orderNumber,
    required String customerName,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: 'Order ready alert',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      color: AppColors.success,
    );
    await _plugin.show(
      orderId.hashCode + 1,
      '✅ Suit Ready — $orderNumber',
      '$customerName ko inform karein ke suit collect karein.',
      const NotificationDetails(android: androidDetails),
    );
  }

  static Future<void> cancelOrderNotification(String orderId) async {
    await _plugin.cancel(orderId.hashCode);
    await _plugin.cancel(orderId.hashCode + 1);
    await _plugin.cancel(_deliveryReminderId(orderId));
  }
}
