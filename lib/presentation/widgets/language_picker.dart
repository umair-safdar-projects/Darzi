import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:darzis/data/services/language_service.dart';
import 'package:darzis/l10n/app_strings.dart';
import 'package:darzis/l10n/app_translations.dart';

/// A 3-option language selector card embedded in the Settings screen.
class LanguagePicker extends StatelessWidget {
  const LanguagePicker({super.key});

  static const _options = [
    _LangOption(locale: AppLocales.romanUrdu, emoji: '🇵🇰', label: 'Roman Urdu',  sublabel: 'Aasan Urdu'),
    _LangOption(locale: AppLocales.urdu,      emoji: '🇵🇰', label: 'اردو',         sublabel: 'Urdu Script'),
    _LangOption(locale: AppLocales.english,   emoji: '🇬🇧', label: 'English',      sublabel: 'International'),
  ];

  @override
  Widget build(BuildContext context) {
    final langService = Get.find<LanguageService>();
    return Obx(() {
      final current = langService.currentLocale.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S.languageSection.tr,
            style: const TextStyle(
              color: AppColors.accentGold,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: _options.map((opt) {
              final isSelected = current == opt.locale;
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    langService.changeLanguage(opt.locale);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.accentGold.withValues(alpha: 0.12)
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected ? AppColors.accentGold : AppColors.border,
                        width: isSelected ? 2 : 1,
                      ),
                      boxShadow: isSelected
                          ? [BoxShadow(color: AppColors.accentGold.withValues(alpha: 0.2), blurRadius: 8)]
                          : null,
                    ),
                    child: Column(
                      children: [
                        Text(opt.emoji, style: const TextStyle(fontSize: 22)),
                        const SizedBox(height: 6),
                        Text(
                          opt.label,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: isSelected ? AppColors.accentGold : AppColors.textMain,
                            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          opt.sublabel,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10,
                          ),
                        ),
                        if (isSelected) ...[
                          const SizedBox(height: 6),
                          Container(
                            width: 6, height: 6,
                            decoration: const BoxDecoration(
                              color: AppColors.accentGold,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      );
    });
  }
}

class _LangOption {
  final Locale locale;
  final String emoji;
  final String label;
  final String sublabel;
  const _LangOption({
    required this.locale,
    required this.emoji,
    required this.label,
    required this.sublabel,
  });
}
