import 'package:get/get.dart';
import 'package:darzis/core/routes/app_routes.dart';
import 'package:darzis/data/providers/local_storage_service.dart';

class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    _navigateToNextScreen();
  }

  void _navigateToNextScreen() async {
    await Future.delayed(const Duration(milliseconds: 2500));

    final storage = Get.find<LocalStorageService>();
    if (!storage.hasSeenOnboarding) {
      Get.offAllNamed(AppRoutes.ONBOARDING);
    } else {
      Get.offAllNamed(AppRoutes.MAIN_LAYOUT);
    }
  }
}
