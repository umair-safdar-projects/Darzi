import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:darzis/core/utils/app_notifier.dart';
import 'package:darzis/core/utils/phone_utils.dart';
import 'package:darzis/data/models/customer_model.dart';
import 'package:darzis/data/models/measurement_model.dart';
import 'package:darzis/data/models/order_model.dart';
import 'package:darzis/data/services/whatsapp_image_share_service.dart';
import 'package:darzis/presentation/widgets/karigar_receipt_template.dart';

/// Captures and shares karigar order sheet images directly to WhatsApp.
class KarigarReceiptShareService {
  KarigarReceiptShareService._();

  static final _screenshotController = ScreenshotController();

  /// High pixel ratio for crisp text and embedded photos in WhatsApp.
  static const capturePixelRatio = 4.5;

  static Future<void> shareOrderImageToKarigar({
    required OrderModel order,
    required String shopName,
    required String workerPhone,
    CustomerModel? customer,
    MeasurementModel? measurement,
    String? shareText,
  }) async {
    final phone = PhoneUtils.formatPakistaniNumber(workerPhone.trim());
    if (phone.isEmpty) {
      AppNotifier.error('Error', 'Karigar ka WhatsApp number zaroori hai.');
      return;
    }

    try {
      final receiptWidget = KarigarReceiptTemplate.buildKarigarReceiptTemplate(
        order: order,
        shopName: shopName,
        customer: customer,
        measurement: measurement,
      );

      final bytes = await _screenshotController.captureFromWidget(
        receiptWidget,
        pixelRatio: capturePixelRatio,
        delay: const Duration(milliseconds: 500),
        targetSize: Size(
          KarigarReceiptTemplate.receiptWidth,
          KarigarReceiptTemplate.captureLayoutHeight,
        ),
      );

      if (bytes.isEmpty) {
        AppNotifier.error('Error', 'Receipt image capture failed.');
        return;
      }

      final cacheDir = await getTemporaryDirectory();
      final filePath = '${cacheDir.path}/order_${order.id}_receipt.png';
      await File(filePath).writeAsBytes(bytes);

      final caption = shareText ?? 'Karigar order sheet — ${order.orderNumber}';

      await WhatsAppImageShareService.shareImageToContact(
        filePath: filePath,
        phone: phone,
        caption: caption,
      );
    } catch (e) {
      AppNotifier.error('Error', 'Receipt share karne mein masla hua.');
    }
  }
}
