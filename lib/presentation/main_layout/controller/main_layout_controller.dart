import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:home_widget/home_widget.dart';
import 'package:darzis/data/services/home_widget_service.dart';
import 'package:darzis/data/services/notification_service.dart';
import 'package:darzis/presentation/customer_list/controller/customer_list_controller.dart';
import 'package:darzis/presentation/widgets/quick_entry_sheet.dart';

class MainLayoutController extends GetxController with WidgetsBindingObserver {
  final currentIndex = 0.obs;
  StreamSubscription<Uri?>? _widgetClickSub;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    NotificationService.refreshAll();
    HomeWidgetService.syncFromStorage();
    _listenForWidgetLaunch();
  }

  @override
  void onClose() {
    _widgetClickSub?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  void _listenForWidgetLaunch() {
    HomeWidget.initiallyLaunchedFromHomeWidget().then(_handleWidgetUri);
    _widgetClickSub = HomeWidget.widgetClicked.listen(_handleWidgetUri);
  }

  void _handleWidgetUri(Uri? uri) {
    if (uri == null) return;
    if (uri.host != 'quick-add') return;

    Future.delayed(const Duration(milliseconds: 350), () {
      if (!Get.isRegistered<MainLayoutController>()) return;
      Get.bottomSheet(
        const QuickEntrySheet(),
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
      );
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      NotificationService.refreshAll();
      HomeWidgetService.syncFromStorage();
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
