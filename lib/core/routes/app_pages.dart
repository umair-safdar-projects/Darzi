import 'package:get/get.dart';
import 'package:darzis/core/routes/app_routes.dart';
import 'package:darzis/presentation/main_layout/binding/main_layout_binding.dart';
import 'package:darzis/presentation/main_layout/screen_view/main_layout_screen.dart';
import 'package:darzis/presentation/digital_register/binding/digital_register_binding.dart';
import 'package:darzis/presentation/digital_register/screen_view/digital_register_screen.dart';
import 'package:darzis/presentation/customer_identification/binding/customer_identification_binding.dart';
import 'package:darzis/presentation/customer_identification/screen_view/customer_identification_screen.dart';
import 'package:darzis/presentation/measurement_wizard/binding/measurement_wizard_binding.dart';
import 'package:darzis/presentation/measurement_wizard/screen_view/measurement_wizard_screen.dart';
import 'package:darzis/presentation/dashboard/binding/dashboard_binding.dart';
import 'package:darzis/presentation/dashboard/screen_view/dashboard_screen.dart';
import 'package:darzis/presentation/voice_entry/binding/voice_entry_binding.dart';
import 'package:darzis/presentation/voice_entry/screen_view/voice_entry_screen.dart';
import 'package:darzis/presentation/customer_profile/binding/customer_profile_binding.dart';
import 'package:darzis/presentation/customer_profile/screen_view/customer_profile_screen.dart';
import 'package:darzis/presentation/shop_settings/binding/shop_settings_binding.dart';
import 'package:darzis/presentation/shop_settings/screen_view/shop_settings_screen.dart';
import 'package:darzis/presentation/shop_settings/binding/whatsapp_templates_binding.dart';
import 'package:darzis/presentation/shop_settings/screen_view/whatsapp_templates_screen.dart';
import 'package:darzis/presentation/customer_list/binding/customer_list_binding.dart';
import 'package:darzis/presentation/customer_list/screen_view/customer_list_screen.dart';
import 'package:darzis/presentation/delivery_calendar/binding/delivery_calendar_binding.dart';
import 'package:darzis/presentation/delivery_calendar/screen_view/delivery_calendar_screen.dart';
import 'package:darzis/presentation/order_detail/binding/order_detail_binding.dart';
import 'package:darzis/presentation/order_detail/screen_view/order_detail_screen.dart';

import 'package:darzis/presentation/splash/binding/splash_binding.dart';
import 'package:darzis/presentation/splash/screen_view/splash_screen.dart';
import 'package:darzis/presentation/onboarding/screen_view/onboarding_screen.dart';

import 'package:darzis/presentation/workers/binding/workers_binding.dart';
import 'package:darzis/presentation/workers/screen_view/workers_screen.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.SPLASH,
      page: () => const SplashScreen(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: AppRoutes.REGISTER,
      page: () => const DigitalRegisterScreen(),
      binding: DigitalRegisterBinding(),
    ),
    GetPage(
      name: AppRoutes.CUSTOMER_IDENTIFICATION,
      page: () => const CustomerIdentificationScreen(),
      binding: CustomerIdentificationBinding(),
    ),
    GetPage(
      name: AppRoutes.CUSTOMER_PROFILE,
      page: () => const CustomerProfileScreen(),
      binding: CustomerProfileBinding(),
    ),
    GetPage(
      name: AppRoutes.MEASUREMENT_WIZARD,
      page: () => const MeasurementWizardScreen(),
      binding: MeasurementWizardBinding(),
    ),
    GetPage(
      name: AppRoutes.DASHBOARD,
      page: () => const DashboardScreen(),
      binding: DashboardBinding(),
    ),
    GetPage(
      name: AppRoutes.VOICE_ENTRY,
      page: () => const VoiceEntryScreen(),
      binding: VoiceEntryBinding(),
    ),
    GetPage(
      name: AppRoutes.SHOP_SETTINGS,
      page: () => const ShopSettingsScreen(),
      binding: ShopSettingsBinding(),
    ),
    GetPage(
      name: AppRoutes.DELIVERY_CALENDAR,
      page: () => const DeliveryCalendarScreen(),
      binding: DeliveryCalendarBinding(),
    ),
    GetPage(
      name: AppRoutes.CUSTOMER_LIST,
      page: () => const CustomerListScreen(),
      binding: CustomerListBinding(),
    ),
    GetPage(
      name: AppRoutes.ORDER_DETAIL,
      page: () => const OrderDetailScreen(),
      binding: OrderDetailBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.ONBOARDING,
      page: () => const OnboardingScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.MAIN_LAYOUT,
      page: () => const MainLayoutScreen(),
      binding: MainLayoutBinding(),
    ),
    GetPage(
      name: AppRoutes.WHATSAPP_TEMPLATES,
      page: () => const WhatsAppTemplatesScreen(),
      binding: WhatsAppTemplatesBinding(),
    ),
    GetPage(
      name: AppRoutes.WORKERS,
      page: () => const WorkersScreen(),
      binding: WorkersBinding(),
    ),
  ];
}
