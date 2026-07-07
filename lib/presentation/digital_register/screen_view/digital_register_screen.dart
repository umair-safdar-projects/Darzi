import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:darzis/core/routes/app_routes.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:darzis/l10n/app_strings.dart';
import '../controller/digital_register_controller.dart';
import 'package:darzis/data/models/order_model.dart';
import 'package:darzis/presentation/widgets/quick_entry_sheet.dart';

// Helper to get responsive sizes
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
      appBar: AppBar(
        elevation: 0,
        title: Text(
          S.registerTitle.tr,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: _responsiveSize(context, 20, 22, 24),
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: false,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(color: AppColors.border, width: 1.0),
            ),
            child: IconButton(
              icon: Icon(
                Icons.mic_rounded,
                color: AppColors.accentGold,
                size: _responsiveSize(context, 22, 26, 30),
              ),
              onPressed: () => Get.toNamed(AppRoutes.VOICE_ENTRY),
              tooltip: S.voiceEntryTooltip.tr,
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          children: [
            _buildSearchBar(context),
            const SizedBox(height: 12),
            _buildFilters(context),
            const SizedBox(height: 16),
            Expanded(child: _buildOrderList(context)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'new_order_fab',
        onPressed: () => Get.bottomSheet(
          const QuickEntrySheet(),
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
        ),
        backgroundColor: AppColors.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        icon: Icon(Icons.add, color: Colors.white, size: _responsiveSize(context, 22, 24, 28)),
        label: Text(
          S.newOrderBtn.tr,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: _responsiveSize(context, 13, 15, 17),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return TextField(
      onChanged: controller.searchQuery,
      style: TextStyle(
        color: AppColors.textPrimary,
        fontSize: _responsiveSize(context, 14, 15, 16),
      ),
      decoration: InputDecoration(
        hintText: S.customerSearchHint.tr,
        hintStyle: const TextStyle(color: AppColors.textMuted),
        filled: true,
        fillColor: AppColors.surface,
        prefixIcon: Icon(
          Icons.search,
          color: AppColors.textSecondary,
          size: _responsiveSize(context, 18, 20, 22),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: _responsiveSize(context, 16, 18, 20),
          vertical: _responsiveSize(context, 12, 14, 16),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.0),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.0),
          borderSide: const BorderSide(color: AppColors.border, width: 1.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.0),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildFilters(BuildContext context) {
    final filters = <String, String>{
      'ALL': S.filterAll.tr,
      'CUTTING': "✂️ ${S.statusCutting.tr}",
      'STITCHING': "🪡 ${S.statusStitching.tr}",
      'READY': "✅ ${S.statusReady.tr}",
      'OVERDUE': "🔴 ${S.statusOverdue.tr}",
    };
    return SizedBox(
      height: _responsiveSize(context, 44, 52, 60),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (ctx, i) => const SizedBox(width: 12),
        itemBuilder: (ctx, i) {
          final entry = filters.entries.elementAt(i);
          return Obx(() {
            final isSelected = controller.currentFilter.value == entry.key;
            return GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                controller.filterRegister(entry.key);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(
                  horizontal: _responsiveSize(context, 14, 16, 18),
                  vertical: _responsiveSize(context, 8, 10, 12),
                ),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.surface,
                  borderRadius: BorderRadius.circular(16.0),
                  border: isSelected ? null : Border.all(color: AppColors.border, width: 1.0),
                ),
                child: Text(
                  entry.value,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                    fontSize: _responsiveSize(context, 12, 13, 14),
                  ),
                ),
              ),
            );
          });
        },
      ),
    );
  }

  Widget _buildOrderList(BuildContext context) {
    return Obx(() {
      if (controller.filteredList.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "✂️",
                  style: TextStyle(fontSize: _responsiveSize(context, 56, 64, 72)),
                ),
                const SizedBox(height: 24),
                Text(
                    S.noOrders.tr,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: _responsiveSize(context, 18, 20, 22),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    S.noOrdersSub.tr,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: _responsiveSize(context, 12, 14, 15),
                    ),
                  ),
                  const SizedBox(height: 36),
                  GestureDetector(
                    onTap: () => Get.bottomSheet(
                      const QuickEntrySheet(),
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                    ),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        vertical: _responsiveSize(context, 12, 14, 16),
                        horizontal: _responsiveSize(context, 24, 28, 32),
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.primary, AppColors.primaryDark],
                        ),
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: Text(
                        S.quickEntry.tr,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: _responsiveSize(context, 14, 15, 16),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      }
      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(0, 0, 0, 100),
        itemCount: controller.filteredList.length,
        itemBuilder: (context, index) => _OrderCard(
          order: controller.filteredList[index],
          controller: controller,
        ),
      );
    });
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  final DigitalRegisterController controller;

  const _OrderCard({required this.order, required this.controller});

  @override
  Widget build(BuildContext context) {
    final customer = controller.getCustomer(order.customerId);
    final customerName = customer?.name ?? 'Unknown';
    final statusColor = _getStatusColor(order.status);
    final statusBgColor = _getStatusBgColor(order.status);

    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.ORDER_DETAIL, arguments: order),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(
            color: AppColors.border,
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left Column Data Column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Row 1: Customer Name
                    Text(
                      customerName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Row 2: Secondary Metadata
                    Text(
                      "Order #${order.orderNumber} • ${order.suitType ?? 'Suit'}",
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Row 3: Status — tap to change
                    GestureDetector(
                      onTap: () => controller.showStatusUpdateSheet(order),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: statusBgColor,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: statusColor.withValues(alpha: 0.35)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _localizedStatus(order.status),
                              style: TextStyle(
                                color: statusColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(Icons.edit_outlined, size: 12, color: statusColor),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // Right Column Financial/Action Block
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Balance Due — tap to record payment
                  GestureDetector(
                    onTap: order.balanceDue > 0
                        ? () => controller.showCollectPaymentSheet(order)
                        : null,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          order.balanceDue > 0
                              ? 'Rs. ${order.balanceDue.toStringAsFixed(0)}'
                              : S.paymentSettled.tr,
                          style: TextStyle(
                            fontSize: order.balanceDue > 0 ? 15 : 12,
                            fontWeight: FontWeight.w800,
                            color: order.balanceDue > 0
                                ? AppColors.danger
                                : AppColors.success,
                          ),
                        ),
                        if (order.balanceDue > 0)
                          Text(
                            S.markPaidBtn.tr,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.success.withValues(alpha: 0.9),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () {
                      controller.triggerWhatsAppIntent(order);
                    },
                    child: Container(
                      width: 45,
                      height: 45,
                      decoration: BoxDecoration(
                        color: AppColors.successLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.message,
                        color: AppColors.whatsApp,
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusBgColor(String status) {
    switch (status.toLowerCase()) {
      case 'cutting':  return AppColors.warningLight;
      case 'stitching': return AppColors.infoLight;
      case 'ready':   return AppColors.successLight;
      case 'overdue': return AppColors.dangerLight;
      default:        return AppColors.surfaceSoft;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'cutting':   return AppColors.warning;
      case 'stitching': return AppColors.info;
      case 'trial':     return AppColors.accentGold;
      case 'ready':     return AppColors.success;
      case 'overdue':   return AppColors.danger;
      default:          return AppColors.textSecondary;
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
