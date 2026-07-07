import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:darzis/core/utils/app_notifier.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:darzis/data/services/whatsapp_template_service.dart';
import '../controller/whatsapp_templates_controller.dart';

class WhatsAppTemplatesScreen extends GetView<WhatsAppTemplatesController> {
  const WhatsAppTemplatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('WhatsApp Templates'),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: controller.resetToDefault,
            child: const Text('Reset', style: TextStyle(color: AppColors.accentGold)),
          ),
          Obx(() => IconButton(
                icon: controller.isSaving.value
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: AppColors.accentGold, strokeWidth: 2),
                      )
                    : const Icon(Icons.check, color: AppColors.accentGold),
                onPressed: controller.isSaving.value ? null : controller.saveTemplates,
              )),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoBanner(),
              const SizedBox(height: 24),
              _buildTemplateEditor(
                'Booking Confirmed',
                controller.bookingController,
                WhatsAppTemplateType.booking,
              ),
              const SizedBox(height: 16),
              _buildTemplateEditor(
                'Suit Ready for Pickup',
                controller.readyController,
                WhatsAppTemplateType.ready,
              ),
              const SizedBox(height: 16),
              _buildTemplateEditor(
                'Overdue Follow-Up',
                controller.overdueController,
                WhatsAppTemplateType.overdue,
              ),
              const SizedBox(height: 16),
              _buildTemplateEditor(
                'Payment Reminder',
                controller.paymentController,
                WhatsAppTemplateType.payment,
              ),
              const SizedBox(height: 16),
              _buildTemplateEditor(
                'Delivery Today',
                controller.deliveryController,
                WhatsAppTemplateType.delivery,
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.info_outline, color: AppColors.info, size: 20),
              SizedBox(width: 8),
              Text(
                'How Templates Work',
                style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textMain),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'You can edit your greeting and closing message only. Order details like order number, delivery date, and payment are added automatically and cannot be removed.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 12),
          const Text(
            'You may use these in your message:',
            style: TextStyle(color: AppColors.textMain, fontSize: 12, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: WhatsAppTemplateService.customPlaceholders.map((p) => GestureDetector(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: p));
                    AppNotifier.info('Copied', '$p copied to clipboard', const Duration(seconds: 1));
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.infoLight,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      p,
                      style: const TextStyle(color: AppColors.info, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                )).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildTemplateEditor(
    String title,
    TextEditingController textController,
    WhatsAppTemplateType type,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(color: AppColors.textMain, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        const Text(
          'Your message',
          style: TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: textController,
          maxLines: 6,
          minLines: 3,
          style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.surface,
            hintText: 'Write greeting and closing lines here...',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.accentGold, width: 2),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _buildLockedOrderDetailsBlock(type),
        const SizedBox(height: 12),
        _buildPreviewCard(type, textController),
      ],
    );
  }

  Widget _buildLockedOrderDetailsBlock(WhatsAppTemplateType type) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.accentGold.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lock_outline, size: 16, color: AppColors.accentGold.withValues(alpha: 0.9)),
              const SizedBox(width: 6),
              Text(
                'Order details (auto-included)',
                style: TextStyle(
                  color: AppColors.accentGold.withValues(alpha: 0.95),
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            WhatsAppTemplateService.orderDetailsBlock(type),
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'These lines are always added to the message and filled from the order automatically.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewCard(WhatsAppTemplateType type, TextEditingController textController) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: textController,
      builder: (context, value, _) {
        final preview = controller.previewMessage(type, value.text);
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Preview',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                preview,
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, height: 1.45),
              ),
            ],
          ),
        );
      },
    );
  }
}
