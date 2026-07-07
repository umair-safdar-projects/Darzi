import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'translations/en.dart';
import 'translations/ur.dart';
import 'translations/roman_urdu.dart';

/// Wires the three language maps into GetX's translation engine.
/// GetX resolves 'key'.tr using the active locale automatically.
class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        'en_US': en,
        'ur_PK': ur,
        'ro_PK': romanUrdu, // 'ro' = Roman Urdu (custom locale code)
      };
}

/// Locale constants used throughout the app.
abstract class AppLocales {
  static const english    = Locale('en', 'US');
  static const urdu       = Locale('ur', 'PK');
  static const romanUrdu  = Locale('ro', 'PK');

  static const all = [english, urdu, romanUrdu];

  static String nameOf(Locale locale) {
    if (locale == urdu) return 'اردو';
    if (locale == romanUrdu) return 'Roman Urdu';
    return 'English';
  }
}
