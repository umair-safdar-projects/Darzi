import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:darzis/data/providers/local_storage_service.dart';
import 'package:darzis/data/services/whatsapp_template_service.dart';
import 'package:darzis/core/utils/app_notifier.dart';

class WhatsAppTemplatesController extends GetxController {
  final _storage = Get.find<LocalStorageService>();

  final bookingController = TextEditingController();
  final readyController = TextEditingController();
  final overdueController = TextEditingController();
  final paymentController = TextEditingController();
  final deliveryController = TextEditingController();

  final isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadTemplates();
  }

  void _loadTemplates() {
    final settings = _storage.shopSettings;
    bookingController.text = _loadCustomMessage(
      settings.bookingTemplate,
      WhatsAppTemplateType.booking,
    );
    readyController.text = _loadCustomMessage(
      settings.readyTemplate,
      WhatsAppTemplateType.ready,
    );
    overdueController.text = _loadCustomMessage(
      settings.overdueTemplate,
      WhatsAppTemplateType.overdue,
    );
    paymentController.text = _loadCustomMessage(
      settings.paymentTemplate,
      WhatsAppTemplateType.payment,
    );
    deliveryController.text = _loadCustomMessage(
      settings.deliveryTemplate,
      WhatsAppTemplateType.delivery,
    );
  }

  String _loadCustomMessage(String saved, WhatsAppTemplateType type) {
    final migrated = WhatsAppTemplateService.migrateToCustomMessage(saved, type);
    return migrated.trim().isNotEmpty
        ? migrated
        : WhatsAppTemplateService.defaultCustomMessage(type);
  }

  void insertPlaceholder(TextEditingController controller, String placeholder) {
    final text = controller.text;
    final selection = controller.selection;

    if (selection.baseOffset == -1 || selection.extentOffset == -1) {
      controller.text = text + placeholder;
      controller.selection = TextSelection.collapsed(offset: controller.text.length);
    } else {
      final newText = text.replaceRange(selection.start, selection.end, placeholder);
      controller.text = newText;
      controller.selection = TextSelection.collapsed(offset: selection.start + placeholder.length);
    }
  }

  Future<void> saveTemplates() async {
    final entries = [
      (bookingController, WhatsAppTemplateType.booking),
      (readyController, WhatsAppTemplateType.ready),
      (overdueController, WhatsAppTemplateType.overdue),
      (paymentController, WhatsAppTemplateType.payment),
      (deliveryController, WhatsAppTemplateType.delivery),
    ];

    for (final entry in entries) {
      final error = WhatsAppTemplateService.validateCustomMessage(entry.$1.text);
      if (error != null) {
        AppNotifier.error('Invalid Template', error);
        return;
      }
    }

    isSaving.value = true;
    try {
      final settings = _storage.shopSettings;
      settings.bookingTemplate = WhatsAppTemplateService.sanitizeCustomMessage(bookingController.text);
      settings.readyTemplate = WhatsAppTemplateService.sanitizeCustomMessage(readyController.text);
      settings.overdueTemplate = WhatsAppTemplateService.sanitizeCustomMessage(overdueController.text);
      settings.paymentTemplate = WhatsAppTemplateService.sanitizeCustomMessage(paymentController.text);
      settings.deliveryTemplate = WhatsAppTemplateService.sanitizeCustomMessage(deliveryController.text);
      await settings.save();

      AppNotifier.success('Saved', 'Templates saved successfully');
    } finally {
      isSaving.value = false;
    }
  }

  void resetToDefault() {
    bookingController.text = WhatsAppTemplateService.defaultCustomMessage(WhatsAppTemplateType.booking);
    readyController.text = WhatsAppTemplateService.defaultCustomMessage(WhatsAppTemplateType.ready);
    overdueController.text = WhatsAppTemplateService.defaultCustomMessage(WhatsAppTemplateType.overdue);
    paymentController.text = WhatsAppTemplateService.defaultCustomMessage(WhatsAppTemplateType.payment);
    deliveryController.text = WhatsAppTemplateService.defaultCustomMessage(WhatsAppTemplateType.delivery);
  }

  String previewMessage(WhatsAppTemplateType type, String customMessage) {
    return WhatsAppTemplateService.composeMessage(
      type,
      customMessage,
      customerName: 'Ahmed Khan',
      orderNumber: 'ORD-0042',
      suitType: 'Shalwar Kameez',
      totalAmount: 5000,
      advance: 2000,
      balance: 3000,
      deliveryDate: DateTime.now().add(const Duration(days: 7)),
    );
  }

  @override
  void onClose() {
    bookingController.dispose();
    readyController.dispose();
    overdueController.dispose();
    paymentController.dispose();
    deliveryController.dispose();
    super.onClose();
  }
}
