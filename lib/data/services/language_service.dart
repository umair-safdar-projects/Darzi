import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:darzis/data/providers/local_storage_service.dart';
import 'package:darzis/l10n/app_translations.dart';

const _kLangKey = 'app_language'; // key stored in Hive settingsBox

class LanguageService extends GetxService {
  final LocalStorageService _storage = Get.find<LocalStorageService>();

  // Reactive locale so the UI can observe changes.
  late final Rx<Locale> currentLocale;

  Future<LanguageService> init() async {
    final saved = _storage.settingsBox.get(_kLangKey) as String?;
    final locale = _localeFromCode(saved);
    currentLocale = locale.obs;
    // Apply immediately so GetMaterialApp picks it up on first build.
    Get.updateLocale(locale);
    return this;
  }

  /// Switch language and persist the choice.
  void changeLanguage(Locale locale) {
    currentLocale.value = locale;
    Get.updateLocale(locale);
    _storage.settingsBox.put(_kLangKey, '${locale.languageCode}_${locale.countryCode}');
  }

  /// True when the current locale is RTL (Urdu script).
  bool get isRtl => currentLocale.value == AppLocales.urdu;

  // ── Helpers ───────────────────────────────────────────────────────────────
  Locale _localeFromCode(String? code) {
    switch (code) {
      case 'ur_PK': return AppLocales.urdu;
      case 'ro_PK': return AppLocales.romanUrdu;
      default:      return AppLocales.romanUrdu; // default to Roman Urdu — best for target audience
    }
  }
}
