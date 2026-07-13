import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:darzis/l10n/app_strings.dart';
import 'package:darzis/presentation/widgets/measurements_display_grid.dart';
import 'package:darzis/presentation/widgets/bento_tile.dart';
import 'package:intl/intl.dart';
import '../controller/customer_profile_controller.dart';

class CustomerProfileScreen extends GetView<CustomerProfileController> {
  const CustomerProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(S.customerProfileTitle.tr, style: const TextStyle(fontWeight: FontWeight.w800)),
        centerTitle: true,
      ),
      body: Obx(() {
        if (controller.customer.value == null) {
          return Center(child: Text(S.loading.tr, style: const TextStyle(color: AppColors.textMuted)));
        }
        final customer = controller.customer.value!;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeroBento(customer.name, customer.phone, customer.profileImagePath),
              const SizedBox(height: AppColors.bentoGap),
              _buildContactBento(),
              const SizedBox(height: AppColors.bentoGap),
              BentoSectionLabel(S.currentMeasurements.tr),
              const SizedBox(height: 8),
              _buildMeasurementsBento(),
              const SizedBox(height: AppColors.bentoGap),
              BentoSectionLabel(S.orderHistory.tr),
              const SizedBox(height: 8),
              _buildOrderHistoryBento(),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildHeroBento(String name, String phone, String? avatarPath) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 2,
            child: BentoTile(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: controller.pickAndSaveAvatar,
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 44,
                          backgroundColor: AppColors.primarySurface,
                          backgroundImage: avatarPath != null ? FileImage(File(avatarPath)) : null,
                          child: avatarPath == null
                              ? Text(
                                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 32,
                                    fontWeight: FontWeight.w900,
                                  ),
                                )
                              : null,
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              gradient: AppColors.cobaltCoralGradient,
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.surface, width: 2),
                            ),
                            child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    S.tapAvatarHint.tr,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppColors.bentoGap),
          Expanded(
            flex: 3,
            child: BentoTile(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.phone_rounded, size: 16, color: AppColors.primary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          phone.isNotEmpty ? phone : S.noPhone.tr,
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.accentCoralSurface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${controller.orders.length} Orders',
                      style: const TextStyle(color: AppColors.accentCoral, fontWeight: FontWeight.w800, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactBento() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: BentoTile(
              onTap: controller.openWhatsApp,
              gradient: const LinearGradient(
                colors: [AppColors.whatsApp, Color(0xFF128C7E)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderColor: AppColors.whatsApp.withValues(alpha: 0.3),
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.chat_rounded, color: Colors.white, size: 22),
                  SizedBox(width: 8),
                  Text('WhatsApp', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppColors.bentoGap),
          Expanded(
            child: BentoTile(
              onTap: controller.callPhone,
              padding: const EdgeInsets.symmetric(vertical: 16),
              borderColor: AppColors.primary.withValues(alpha: 0.3),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.phone_rounded, color: AppColors.primary, size: 22),
                  SizedBox(width: 8),
                  Text('Call', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMeasurementsBento() {
    final m = controller.measurements.value;
    if (m == null) {
      return BentoTile(
        child: Column(
          children: [
            Icon(Icons.straighten_rounded, size: 40, color: AppColors.primary.withValues(alpha: 0.4)),
            const SizedBox(height: 12),
            const Text('No measurements found.', style: TextStyle(color: AppColors.textMuted)),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: controller.editMeasurements,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppColors.bentoRadius)),
                ),
                child: Text(S.addSizes.tr, style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
      );
    }

    return BentoTile(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MeasurementsDisplayGrid(
            fields: m.displayFields,
            emptyMessage: S.noMeasurementsRecorded.tr,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: controller.editMeasurements,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.accentCoral, width: 1.5),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppColors.bentoRadius)),
              ),
              child: Text(S.editSizes.tr, style: const TextStyle(color: AppColors.accentCoral, fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderHistoryBento() {
    if (controller.orders.isEmpty) {
      return BentoTile(
        child: Center(
          child: Text(S.noOrdersYet.tr, style: const TextStyle(color: AppColors.textMuted)),
        ),
      );
    }

    final widgets = <Widget>[];
    for (int i = 0; i < controller.orders.length; i++) {
      if (i % 4 == 0) {
        widgets.add(_OrderHistoryCard(order: controller.orders[i], wide: true));
      } else {
        final left = controller.orders[i];
        final right = i + 1 < controller.orders.length && (i + 1) % 4 != 0
            ? controller.orders[i + 1]
            : null;
        widgets.add(
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _OrderHistoryCard(order: left)),
                if (right != null) ...[
                  const SizedBox(width: AppColors.bentoGap),
                  Expanded(child: _OrderHistoryCard(order: right)),
                ],
              ],
            ),
          ),
        );
        if (right != null) i++;
      }
      widgets.add(const SizedBox(height: AppColors.bentoGap));
    }

    return Column(children: widgets);
  }
}

class _OrderHistoryCard extends StatelessWidget {
  const _OrderHistoryCard({required this.order, this.wide = false});

  final dynamic order;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final profileController = Get.find<CustomerProfileController>();
    final isCompleted = order.status.toLowerCase() == 'delivered';
    final statusColor = _statusColor(order.status);

    return BentoTile(
      padding: EdgeInsets.all(wide ? 18 : 14),
      borderColor: statusColor.withValues(alpha: 0.2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isCompleted ? Icons.check_circle_rounded : Icons.cut_rounded,
                  color: statusColor,
                  size: wide ? 20 : 16,
                ),
              ),
              const Spacer(),
              Text(
                'Rs. ${order.totalAmount.toStringAsFixed(0)}',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w900,
                  fontSize: wide ? 16 : 13,
                ),
              ),
            ],
          ),
          SizedBox(height: wide ? 14 : 10),
          Text(
            '${order.orderNumber} • ${order.suitType ?? "Shalwar Kameez"}',
            maxLines: wide ? 2 : 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: wide ? 15 : 13,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            DateFormat('MMM dd, yyyy').format(order.bookingDate),
            style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  order.status.toUpperCase(),
                  style: TextStyle(color: statusColor, fontSize: 9, fontWeight: FontWeight.w800),
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => profileController.cloneOrder(order),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    gradient: AppColors.cobaltCoralGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.refresh_rounded, size: 11, color: Colors.white),
                      SizedBox(width: 4),
                      Text('Reorder', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'cutting':
        return AppColors.statusCutting;
      case 'stitching':
        return AppColors.statusStitching;
      case 'ready':
        return AppColors.statusReady;
      case 'delivered':
        return AppColors.textMuted;
      case 'overdue':
        return AppColors.statusOverdue;
      default:
        return AppColors.accentCoral;
    }
  }
}
