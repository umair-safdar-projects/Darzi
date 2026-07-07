import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:darzis/data/models/order_model.dart';
import 'package:darzis/l10n/app_strings.dart';
import 'package:darzis/presentation/digital_register/controller/digital_register_controller.dart';

/// Quick sheet to record full payment (advance = total).
class CollectPaymentSheet extends StatelessWidget {
  const CollectPaymentSheet({
    super.key,
    required this.order,
    this.onPaid,
  });

  final OrderModel order;
  final VoidCallback? onPaid;

  static void show(OrderModel order, {VoidCallback? onPaid}) {
    Get.bottomSheet(
      CollectPaymentSheet(order: order, onPaid: onPaid),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void _markPaid() {
    HapticFeedback.mediumImpact();
    Get.find<DigitalRegisterController>().markOrderFullyPaid(order.id);
    onPaid?.call();
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    final balance = order.balanceDue;
    final isPaid = balance <= 0;

    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            S.collectPaymentTitle.tr,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            order.orderNumber,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 20),
          _row(S.basePriceLabel.tr, 'Rs. ${order.totalAmount.toStringAsFixed(0)}'),
          const SizedBox(height: 8),
          _row(S.advancePaidLabel.tr, 'Rs. ${order.advancePaid.toStringAsFixed(0)}'),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(color: AppColors.border),
          ),
          _row(
            S.balanceDue.tr,
            isPaid ? S.paymentSettled.tr : 'Rs. ${balance.toStringAsFixed(0)}',
            valueColor: isPaid ? AppColors.success : AppColors.accentGold,
            bold: true,
          ),
          const SizedBox(height: 24),
          if (isPaid)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.successLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.success.withValues(alpha: 0.35)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle, color: AppColors.success, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    S.paymentSettled.tr,
                    style: const TextStyle(
                      color: AppColors.success,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            )
          else
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _markPaid,
                icon: const Icon(Icons.payments_outlined, color: Colors.white),
                label: Text(
                  '${S.markPaidBtn.tr} — Rs. ${balance.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _row(
    String label,
    String value, {
    Color valueColor = AppColors.textMain,
    bool bold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 14)),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: bold ? 18 : 15,
            fontWeight: bold ? FontWeight.w900 : FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
