import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:darzis/core/routes/app_routes.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:darzis/l10n/app_strings.dart';
import '../controller/digital_register_controller.dart';
import 'package:darzis/data/models/order_model.dart';
import 'package:darzis/presentation/widgets/quick_entry_sheet.dart';
import 'package:darzis/presentation/widgets/bento_tile.dart';

double _responsiveSize(BuildContext context, double small, double medium, double large) {
  final width = MediaQuery.of(context).size.width;
  if (width < 360) return small;
  if (width < 600) return medium;
  return large;
}

class DigitalRegisterScreen extends GetView<DigitalRegisterController> {
  const DigitalRegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        title: Text(
          S.registerTitle.tr,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: _responsiveSize(context, 20, 22, 24),
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: BentoTile(
              padding: EdgeInsets.zero,
              onTap: () => Get.toNamed(AppRoutes.VOICE_ENTRY),
              child: SizedBox(
                width: 48,
                height: 48,
                child: Icon(
                  Icons.mic_rounded,
                  color: AppColors.accentCoral,
                  size: _responsiveSize(context, 22, 26, 30),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSearchBento(context),
            const SizedBox(height: AppColors.bentoGap),
            _buildFilterBento(context),
            const SizedBox(height: AppColors.bentoGap),
            Expanded(child: _buildOrderBentoGrid(context)),
          ],
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 88),
        child: FloatingActionButton.extended(
          heroTag: 'new_order_fab',
          onPressed: () => Get.bottomSheet(
            const QuickEntrySheet(),
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
          ),
          backgroundColor: AppColors.primary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppColors.bentoRadius),
          ),
          icon: Icon(Icons.add_rounded, color: Colors.white, size: _responsiveSize(context, 22, 24, 28)),
          label: Text(
            S.newOrderBtn.tr,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: _responsiveSize(context, 13, 15, 17),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBento(BuildContext context) {
    return BentoTile(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: TextField(
        onChanged: controller.searchQuery,
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: _responsiveSize(context, 14, 15, 16),
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          hintText: S.customerSearchHint.tr,
          hintStyle: const TextStyle(color: AppColors.textMuted),
          filled: true,
          fillColor: AppColors.surfaceSoft,
          prefixIcon: Icon(Icons.search_rounded, color: AppColors.primary, size: _responsiveSize(context, 20, 22, 24)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget _buildFilterBento(BuildContext context) {
    final filterData = <(String, String, Color, Color)>[
      ('ALL', S.filterAll.tr, AppColors.primary, AppColors.primarySurface),
      ('CUTTING', S.statusCutting.tr, AppColors.statusCutting, AppColors.primarySurface),
      ('STITCHING', S.statusStitching.tr, AppColors.statusStitching, AppColors.accentCoralSurface),
      ('READY', S.statusReady.tr, AppColors.statusReady, AppColors.primarySurface),
      ('OVERDUE', S.statusOverdue.tr, AppColors.danger, AppColors.dangerLight),
    ];

    return BentoTile(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BentoSectionLabel('Status Filter', fontSize: 10),
          const SizedBox(height: 8),
          SizedBox(
            height: _responsiveSize(context, 40, 44, 48),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: filterData.length,
              separatorBuilder: (_, i) => const SizedBox(width: 8),
              itemBuilder: (ctx, i) {
                final (key, label, accent, bg) = filterData[i];
                return Obx(() {
                  final isSelected = controller.currentFilter.value == key;
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      controller.filterRegister(key);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: EdgeInsets.symmetric(
                        horizontal: _responsiveSize(context, 14, 16, 18),
                        vertical: _responsiveSize(context, 8, 10, 10),
                      ),
                      decoration: BoxDecoration(
                        gradient: isSelected ? LinearGradient(colors: [accent, accent.withValues(alpha: 0.85)]) : null,
                        color: isSelected ? null : bg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? accent : AppColors.border,
                          width: isSelected ? 0 : 1,
                        ),
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          color: isSelected ? Colors.white : accent,
                          fontWeight: FontWeight.w800,
                          fontSize: _responsiveSize(context, 11, 12, 13),
                        ),
                      ),
                    ),
                  );
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderBentoGrid(BuildContext context) {
    return Obx(() {
      final orders = controller.filteredList;

      if (orders.isEmpty) {
        return BentoTile(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.content_cut_rounded, color: AppColors.primary, size: _responsiveSize(context, 40, 48, 56)),
              ),
              const SizedBox(height: 20),
              Text(
                S.noOrders.tr,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: _responsiveSize(context, 18, 20, 22),
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(S.noOrdersSub.tr, style: const TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 28),
              GestureDetector(
                onTap: () => Get.bottomSheet(
                  const QuickEntrySheet(),
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 28),
                  decoration: BoxDecoration(
                    gradient: AppColors.cobaltCoralGradient,
                    borderRadius: BorderRadius.circular(AppColors.bentoRadius),
                  ),
                  child: Text(
                    S.quickEntry.tr,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                ),
              ),
            ],
          ),
        );
      }

      return ListView(
        padding: const EdgeInsets.only(bottom: 160),
        children: _buildAsymmetricOrderGrid(context, orders),
      );
    });
  }

  List<Widget> _buildAsymmetricOrderGrid(BuildContext context, List<OrderModel> orders) {
    final widgets = <Widget>[];
    int i = 0;

    while (i < orders.length) {
      if (i % 5 == 0) {
        widgets.add(_OrderBentoCard(order: orders[i], controller: controller, featured: true));
        widgets.add(const SizedBox(height: AppColors.bentoGap));
        i++;
        continue;
      }

      final left = orders[i];
      final right = i + 1 < orders.length ? orders[i + 1] : null;

      widgets.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: right == null ? 1 : 3,
                child: _OrderBentoCard(order: left, controller: controller, compact: right != null),
              ),
              if (right != null) ...[
                const SizedBox(width: AppColors.bentoGap),
                Expanded(
                  flex: 2,
                  child: _OrderBentoCard(order: right, controller: controller, compact: true),
                ),
              ],
            ],
          ),
        ),
      );
      widgets.add(const SizedBox(height: AppColors.bentoGap));
      i += right != null ? 2 : 1;
    }

    return widgets;
  }
}

class _OrderBentoCard extends StatelessWidget {
  const _OrderBentoCard({
    required this.order,
    required this.controller,
    this.featured = false,
    this.compact = false,
  });

  final OrderModel order;
  final DigitalRegisterController controller;
  final bool featured;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final customer = controller.getCustomer(order.customerId);
    final customerName = customer?.name ?? 'Unknown';
    final statusColor = _statusColor(order.status);
    final statusBg = _statusBg(order.status);

    return BentoTile(
      onTap: () => Get.toNamed(AppRoutes.ORDER_DETAIL, arguments: order),
      padding: EdgeInsets.all(featured ? 20 : (compact ? 14 : 16)),
      borderColor: featured ? statusColor.withValues(alpha: 0.35) : AppColors.border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(_statusIcon(order.status), color: statusColor, size: featured ? 22 : 18),
              ),
              const Spacer(),
              if (!compact || featured)
                GestureDetector(
                  onTap: () => controller.triggerWhatsAppIntent(order),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.successLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.chat_bubble_rounded, color: AppColors.whatsApp, size: 18),
                  ),
                ),
            ],
          ),
          SizedBox(height: featured ? 16 : 12),
          Text(
            customerName,
            maxLines: featured ? 2 : 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: featured ? 20 : (compact ? 14 : 16),
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '#${order.orderNumber}',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: featured ? 14 : 10),
          GestureDetector(
            onTap: () => controller.showStatusUpdateSheet(order),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: statusBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: statusColor.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _localizedStatus(order.status),
                    style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.edit_rounded, size: 11, color: statusColor),
                ],
              ),
            ),
          ),
          if (featured || !compact) ...[
            const SizedBox(height: 12),
            GestureDetector(
              onTap: order.balanceDue > 0 ? () => controller.showCollectPaymentSheet(order) : null,
              child: Row(
                children: [
                  Text(
                    order.balanceDue > 0
                        ? 'Rs. ${order.balanceDue.toStringAsFixed(0)}'
                        : S.paymentSettled.tr,
                    style: TextStyle(
                      fontSize: featured ? 18 : 14,
                      fontWeight: FontWeight.w900,
                      color: order.balanceDue > 0 ? AppColors.accentCoral : AppColors.success,
                    ),
                  ),
                  if (order.balanceDue > 0) ...[
                    const SizedBox(width: 6),
                    Icon(Icons.touch_app_rounded, size: 14, color: AppColors.primary.withValues(alpha: 0.7)),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _statusBg(String status) {
    switch (status.toLowerCase()) {
      case 'cutting':
        return AppColors.primarySurface;
      case 'stitching':
        return AppColors.accentCoralSurface;
      case 'ready':
        return AppColors.primarySurface;
      case 'overdue':
        return AppColors.dangerLight;
      default:
        return AppColors.surfaceSoft;
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'cutting':
        return AppColors.statusCutting;
      case 'stitching':
        return AppColors.statusStitching;
      case 'trial':
        return AppColors.accentCoral;
      case 'ready':
        return AppColors.statusReady;
      case 'overdue':
        return AppColors.danger;
      default:
        return AppColors.textSecondary;
    }
  }

  IconData _statusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'cutting':
        return Icons.content_cut_rounded;
      case 'stitching':
        return Icons.straighten_rounded;
      case 'ready':
        return Icons.checkroom_rounded;
      default:
        return Icons.receipt_long_rounded;
    }
  }

  String _localizedStatus(String status) {
    switch (status.toLowerCase()) {
      case 'cutting':
        return S.statusCutting.tr;
      case 'stitching':
        return S.statusStitching.tr;
      case 'trial':
        return S.statusTrial.tr;
      case 'ready':
        return S.statusReady.tr;
      case 'overdue':
        return S.statusOverdue.tr;
      case 'delivered':
        return S.statusDelivered.tr;
      default:
        return status;
    }
  }
}
