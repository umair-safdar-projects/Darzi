import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:darzis/data/services/home_widget_service.dart';
import 'package:darzis/data/services/notification_service.dart';
import 'package:darzis/data/services/widget_action_service.dart';
import 'package:darzis/presentation/customer_list/controller/customer_list_controller.dart';

class MainLayoutController extends GetxController with WidgetsBindingObserver {
  final currentIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    NotificationService.refreshAll();
    HomeWidgetService.syncFromStorage();
    unawaited(_captureWidgetAction());
  }

  Future<void> _captureWidgetAction() async {
    await WidgetActionService.capturePendingWidgetAction();
    WidgetActionService.tryExecutePendingWidgetAction();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      NotificationService.refreshAll();
      HomeWidgetService.syncFromStorage();
      unawaited(_captureWidgetAction());
    }
  }

  void changeTab(int index) {
    if (index == 2) return; // Ignore the dummy middle button
    final actualIndex = index > 2 ? index - 1 : index;
    currentIndex.value = actualIndex;
    if (actualIndex == 3) {
      CustomerListController.refreshIfRegistered();
    }
  }
  
  // A getter for the BottomNavigationBar to use
  int get bottomNavIndex => currentIndex.value >= 2 ? currentIndex.value + 1 : currentIndex.value;
}
