import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:darzis/data/models/order_model.dart';
import 'package:darzis/data/models/customer_model.dart';
import 'package:darzis/data/providers/local_storage_service.dart';
import 'package:darzis/data/services/whatsapp_template_service.dart';
import 'package:collection/collection.dart';

class WhatsAppTemplateSheet extends StatelessWidget {
  final OrderModel? order;
  final CustomerModel? customer;
  const WhatsAppTemplateSheet({super.key, this.order, this.customer});

  @override
  Widget build(BuildContext context) {
    final storage = Get.find<LocalStorageService>();
    CustomerModel? finalCustomer = customer;
    String customerName = 'Customer';
    String phone = '';

    if (order != null) {
      finalCustomer = storage.customersBox.values.firstWhereOrNull((c) => c.id == order!.customerId);
      customerName = finalCustomer?.name ?? 'Customer';
      phone = finalCustomer?.phone ?? '';
    } else if (customer != null) {
      customerName = customer!.name;
      phone = customer!.phone;
    }

    List<_TemplateItem> templates;
    if (order != null) {
      // Order-specific templates
      templates = [
        _TemplateItem(
          icon: '✅',
          title: 'Order Booking Confirm',
          subtitle: 'Naya order register hone pe bhejein',
          color: AppColors.statusReady,
          getMessage: () => order!.deliveryDate != null
              ? WhatsAppTemplateService.bookingConfirmed(
                  customerName: customerName,
                  orderNumber: order!.orderNumber,
                  suitType: order!.suitType ?? 'Shalwar Kameez',
                  deliveryDate: order!.deliveryDate!,
                  totalAmount: order!.totalAmount,
                  advance: order!.advancePaid,
                )
              : WhatsAppTemplateService.paymentReminder(
                  customerName: customerName,
                  orderNumber: order!.orderNumber,
                  balance: order!.balanceDue,
                ),
        ),
        _TemplateItem(
          icon: '🌟',
          title: 'Suit Tayyar Hai',
          subtitle: 'Ready status pe collect karne ke liye',
          color: AppColors.accentGold,
          getMessage: () => WhatsAppTemplateService.readyForPickup(
            customerName: customerName,
            orderNumber: order!.orderNumber,
            suitType: order!.suitType ?? 'Shalwar Kameez',
            balance: order!.balanceDue,
          ),
        ),
        _TemplateItem(
          icon: '⏰',
          title: 'Delivery Yaad Dilao',
          subtitle: 'Aaj delivery hai — reminder bhejein',
          color: AppColors.statusStitching,
          getMessage: () => WhatsAppTemplateService.deliveryToday(
            customerName: customerName,
            orderNumber: order!.orderNumber,
            suitType: order!.suitType ?? 'Shalwar Kameez',
          ),
        ),
        _TemplateItem(
          icon: '💰',
          title: 'Baki Payment Reminder',
          subtitle: 'Outstanding balance wapas mangwain',
          color: AppColors.statusCutting,
          getMessage: () => WhatsAppTemplateService.paymentReminder(
            customerName: customerName,
            orderNumber: order!.orderNumber,
            balance: order!.balanceDue,
          ),
        ),
        _TemplateItem(
          icon: '🔴',
          title: 'Overdue Follow-up',
          subtitle: 'Purana pending order collect karne ka',
          color: AppColors.statusOverdue,
          getMessage: () => WhatsAppTemplateService.overdueFollowUp(
            customerName: customerName,
            orderNumber: order!.orderNumber,
            balance: order!.balanceDue,
          ),
        ),
      ];
    } else {
      // Customer-only templates
      templates = [
        _TemplateItem(
          icon: '👋',
          title: 'Namaste',
          subtitle: 'Customer ko greet karein',
          color: AppColors.accentGold,
          getMessage: () => 'Namaste $customerName! Aap kaise hain?',
        ),
        _TemplateItem(
          icon: '📅',
          title: 'Naya Order Book Karein',
          subtitle: 'Customer ko naya order lagane ke liye invite karein',
          color: AppColors.statusReady,
          getMessage: () => 'Namaste $customerName! Aapke liye naya suit tayyar karne ka time aa gaya hai. Kab aa sakte hain?',
        ),
        _TemplateItem(
          icon: '🔔',
          title: 'Reminder',
          subtitle: 'General reminder bhejein',
          color: AppColors.statusStitching,
          getMessage: () => 'Namaste $customerName! Aapke suit ke baare mein baat karni thi. Kab available hain?',
        ),
      ];
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.whatsApp.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('📱', style: TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('WhatsApp Message', style: TextStyle(color: AppColors.textMain, fontSize: 18, fontWeight: FontWeight.w800)),
                  Text(
                    phone.isNotEmpty ? phone : 'No phone saved',
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (phone.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.statusOverdue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.statusOverdue.withValues(alpha: 0.4)),
              ),
              child: const Text('⚠️ Is customer ka phone number save nahi hai. Pehle profile mein add karein.', style: TextStyle(color: AppColors.statusOverdue, fontSize: 13)),
            )
          else
            ...templates.map((t) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _buildTemplateCard(t, phone),
            )),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
        ],
      ),
    );
  }

  Widget _buildTemplateCard(_TemplateItem item, String phone) {
    return InkWell(
      onTap: () {
        Get.back();
        WhatsAppTemplateService.launch(phone, item.getMessage());
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: item.color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Text(item.icon, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, style: const TextStyle(color: AppColors.textMain, fontWeight: FontWeight.w700, fontSize: 14)),
                  const SizedBox(height: 2),
                  Text(item.subtitle, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                ],
              ),
            ),
            Icon(Icons.send, color: item.color, size: 18),
          ],
        ),
      ),
    );
  }
}

class _TemplateItem {
  final String icon, title, subtitle;
  final Color color;
  final String Function() getMessage;
  const _TemplateItem({required this.icon, required this.title, required this.subtitle, required this.color, required this.getMessage});
}
