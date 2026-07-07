import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:darzis/l10n/app_strings.dart';
import 'package:darzis/presentation/main_layout/controller/main_layout_controller.dart';
import 'package:darzis/presentation/dashboard/screen_view/dashboard_screen.dart';
import 'package:darzis/presentation/digital_register/screen_view/digital_register_screen.dart';
import 'package:darzis/presentation/delivery_calendar/screen_view/delivery_calendar_screen.dart';
import 'package:darzis/presentation/customer_list/screen_view/customer_list_screen.dart';
import 'package:darzis/presentation/customer_list/controller/customer_list_controller.dart';
import 'package:darzis/core/routes/app_routes.dart';

class MainLayoutScreen extends StatelessWidget {
  const MainLayoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MainLayoutController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Obx(() => IndexedStack(
            index: controller.currentIndex.value,
            children: const [
              DashboardScreen(),
              DigitalRegisterScreen(),
              DeliveryCalendarScreen(),
              CustomerListScreen(),
            ],
          )),
      floatingActionButton: Obx(() {
        final onCustomersTab = controller.currentIndex.value == 3;
        return FloatingActionButton(
          onPressed: () {
            if (onCustomersTab) {
              if (Get.isRegistered<CustomerListController>()) {
                Get.find<CustomerListController>().showAddCustomerSheet();
              }
            } else {
              Get.toNamed(AppRoutes.VOICE_ENTRY);
            }
          },
          backgroundColor: AppColors.primary,
          tooltip: onCustomersTab
              ? S.addCustomerFabTooltip.tr
              : S.voiceEntryTooltip.tr,
          child: Icon(
            onCustomersTab ? Icons.person_add : Icons.mic,
            color: Colors.white,
            size: 28,
          ),
        );
      }),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: Obx(() => Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
              child: BottomNavigationBar(
                currentIndex: controller.bottomNavIndex,
                onTap: controller.changeTab,
                type: BottomNavigationBarType.fixed,
                backgroundColor: AppColors.surface,
                selectedItemColor: AppColors.primary,
                unselectedItemColor: AppColors.textSecondary,
                showUnselectedLabels: true,
                selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal, fontSize: 12),
                items: [
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.dashboard_outlined),
                    activeIcon: const Icon(Icons.dashboard_rounded),
                    label: S.navDashboard.tr,
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.book_outlined),
                    activeIcon: const Icon(Icons.book_rounded),
                    label: S.navRegister.tr,
                  ),
                  const BottomNavigationBarItem(
                    icon: Icon(Icons.mic, color: Colors.transparent),
                    label: '',
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.calendar_today_outlined),
                    activeIcon: const Icon(Icons.calendar_month_rounded),
                    label: S.navCalendar.tr,
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.people_outline),
                    activeIcon: const Icon(Icons.people_rounded),
                    label: S.navCustomers.tr,
                  ),
                ],
              ),
            ),
          )),
    );
  }
}
