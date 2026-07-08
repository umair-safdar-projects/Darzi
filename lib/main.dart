import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:darzis/core/routes/app_pages.dart';
import 'package:darzis/core/routes/app_routes.dart';
import 'package:darzis/core/theme/app_theme.dart';
import 'package:darzis/data/providers/local_storage_service.dart';
import 'package:darzis/data/services/voice_parser_service.dart';
import 'package:darzis/data/services/cloud_sync_service.dart';
import 'package:darzis/data/services/notification_service.dart';
import 'package:darzis/data/services/home_widget_service.dart';
import 'package:darzis/data/services/language_service.dart';
import 'package:darzis/data/services/widget_action_service.dart';
import 'package:darzis/l10n/app_translations.dart';
import 'package:darzis/presentation/digital_register/controller/digital_register_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initServices();
  runApp(const MyApp());
}

Future<void> initServices() async {
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase not configured: $e');
  }

  await Get.putAsync(() => LocalStorageService().init());
  // Language service must be initialised before the UI builds.
  await Get.putAsync(() => LanguageService().init());

  Get.put(VoiceParserService());

  // Initialize DigitalRegisterController globally so it's available everywhere
  Get.put(DigitalRegisterController());

  await NotificationService.init();
  await NotificationService.refreshAll();
  await HomeWidgetService.init();
  await WidgetActionService.capturePendingWidgetAction();

  try {
    await Get.putAsync(() => CloudSyncService().init());
  } catch (e) {
    debugPrint('Cloud Sync Service failed to init: $e');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = Get.find<LocalStorageService>();
    final langService = Get.find<LanguageService>();
    final initialRoute = AppRoutes.SPLASH;

    return GetMaterialApp(
      title: 'Darzis',
      navigatorKey: Get.key,
      theme: AppTheme.luxuryTheme,
      initialRoute: initialRoute,
      getPages: AppPages.pages,
      debugShowCheckedModeBanner: false,

      // ── Localization ─────────────────────────────────────────────────────
      translations: AppTranslations(),
      locale: langService.currentLocale.value,
      fallbackLocale: AppLocales.romanUrdu,
    );
  }
}
