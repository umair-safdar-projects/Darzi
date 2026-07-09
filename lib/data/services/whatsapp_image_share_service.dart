import 'dart:io';

import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:darzis/core/utils/app_notifier.dart';
import 'package:darzis/core/utils/phone_utils.dart';
import 'package:darzis/data/services/whatsapp_template_service.dart';
import 'package:darzis/l10n/app_strings.dart';

/// Shares an image directly to a WhatsApp contact when possible.
class WhatsAppImageShareService {
  WhatsAppImageShareService._();

  static const _channel = MethodChannel('darzis/whatsapp_share');

  static Future<bool> shareImageToContact({
    required String filePath,
    required String phone,
    String? caption,
  }) async {
    final formatted = PhoneUtils.formatPakistaniNumber(phone.trim());
    if (formatted.isEmpty) {
      AppNotifier.error(S.workerShareSelectRequired.tr, S.workerShareSelectRequiredSub.tr);
      return false;
    }

    if (Platform.isAndroid) {
      try {
        final opened = await _channel.invokeMethod<bool>(
          'shareImageToWhatsApp',
          {
            'filePath': filePath,
            'phone': formatted,
            'caption': caption ?? '',
          },
        );
        if (opened == true) return true;
      } on PlatformException catch (e) {
        if (e.code == 'WHATSAPP_NOT_FOUND') {
          AppNotifier.error(S.whatsAppNotFound.tr, S.couldNotOpenWhatsApp.tr);
          return false;
        }
      } catch (_) {}
    }

    // iOS / fallback: native share sheet (user picks WhatsApp + contact).
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(filePath, mimeType: 'image/png')],
          text: caption,
        ),
      );
      return true;
    } catch (_) {
      AppNotifier.error(S.whatsAppNotFound.tr, S.couldNotOpenWhatsApp.tr);
      return false;
    }
  }

  /// Opens WhatsApp chat with [phone] and optional [caption] (text-only fallback).
  static Future<void> openChat({required String phone, String? caption}) {
    return WhatsAppTemplateService.launch(phone, caption ?? '');
  }
}
