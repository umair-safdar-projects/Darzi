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
import 'package:darzis/presentation/widgets/floating_bento_nav.dart';
import 'package:darzis/core/routes/app_routes.dart';

class MainLayoutScreen extends StatelessWidget {
  const MainLayoutScreen({super.key});

  static const _navChangeTabIndices = [0, 1, 3, 4];

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MainLayoutController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      body: Obx(() => IndexedStack(
            index: controller.currentIndex.value,
            children: const [
              DashboardScreen(),
              DigitalRegisterScreen(),
              DeliveryCalendarScreen(),
              CustomerListScreen(),
            ],
          )),
      bottomNavigationBar: Obx(() {
        final onCustomersTab = controller.currentIndex.value == 3;
        return FloatingBentoNav(
          currentIndex: controller.currentIndex.value,
          onTabSelected: (slot) => controller.changeTab(_navChangeTabIndices[slot]),
          centerAction: () {
            if (onCustomersTab) {
              if (Get.isRegistered<CustomerListController>()) {
                Get.find<CustomerListController>().showAddCustomerSheet();
              }
            } else {
              Get.toNamed(AppRoutes.VOICE_ENTRY);
            }
          },
          centerIcon: onCustomersTab ? Icons.person_add_rounded : Icons.mic_rounded,
          centerTooltip: onCustomersTab
              ? S.addCustomerFabTooltip.tr
              : S.voiceEntryTooltip.tr,
          items: [
            FloatingBentoNavItem(
              icon: Icons.grid_view_rounded,
              activeIcon: Icons.grid_view_rounded,
              label: S.navDashboard.tr,
            ),
            FloatingBentoNavItem(
              icon: Icons.view_module_outlined,
              activeIcon: Icons.view_module_rounded,
              label: S.navRegister.tr,
            ),
            FloatingBentoNavItem(
              icon: Icons.calendar_month_outlined,
              activeIcon: Icons.calendar_month_rounded,
              label: S.navCalendar.tr,
            ),
            FloatingBentoNavItem(
              icon: Icons.groups_outlined,
              activeIcon: Icons.groups_rounded,
              label: S.navCustomers.tr,
            ),
          ],
        );
      }),
    );
  }
}
