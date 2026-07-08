import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:darzis/core/routes/app_routes.dart';
import 'package:darzis/core/theme/app_colors.dart';
import '../controller/dashboard_controller.dart';
import 'package:darzis/presentation/digital_register/controller/digital_register_controller.dart';
import 'package:darzis/presentation/widgets/quick_entry_sheet.dart';
import 'package:darzis/presentation/widgets/received_revenue_sheet.dart';
import 'package:darzis/presentation/widgets/outstanding_balance_sheet.dart';
import 'package:darzis/l10n/app_strings.dart';

// Helper to get responsive sizes based on screen width
double _responsiveSize(BuildContext context, double small, double medium, double large) {
  final width = MediaQuery.of(context).size.width;
  if (width < 360) return small;
  if (width < 600) return medium;
  return large;
}

class DashboardScreen extends GetView<DashboardController> {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            children: [
              Container(
                width: _responsiveSize(context, 48, 54, 60),
                height: _responsiveSize(context, 48, 54, 60),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18.0),
                  border: Border.all(color: AppColors.border, width: 1.5),
                  image: const DecorationImage(
                    image: AssetImage('assets/images/app_icon.png'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(
                      () => Text(
                        controller.shopDisplayName.value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: _responsiveSize(context, 20, 22, 24),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Obx(
                      () => Text(
                        controller.todayUrgentCount > 0
                            ? S.dashNeedsAttention.tr.replaceAll('@count', '${controller.todayUrgentCount}')
                            : S.dashAllCaughtUp.tr,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: _responsiveSize(context, 12, 13, 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(color: AppColors.border, width: 1.0),
              boxShadow: AppColors.cardShadow,
            ),
            child: IconButton(
              icon: Icon(
                Icons.settings_outlined,
                color: AppColors.primary,
                size: _responsiveSize(context, 20, 24, 28),
              ),
              onPressed: () => Get.toNamed(AppRoutes.SHOP_SETTINGS),
              tooltip: 'Settings',
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async => controller.refreshAll(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: ListView(
            children: [
              Obx(() => _buildOverdueBanner(context)),
              const SizedBox(height: 20),
              _buildPrimaryActions(context),
              const SizedBox(height: 12),
              _buildKarigarCard(context),
              const SizedBox(height: 24),
              _buildSectionTitle(context, "Today's Focus"),
              const SizedBox(height: 12),
              Obx(() => _buildTodayFocus(context)),
              const SizedBox(height: 24),
              _buildSectionTitle(context, "Workload Overview"),
              const SizedBox(height: 12),
              _buildWorkloadGrid(context),
              const SizedBox(height: 24),
              _buildSectionTitle(context, "Quick Stats"),
              const SizedBox(height: 12),
              _buildFinancialSection(context),
              const SizedBox(height: 24),
              _buildSectionTitle(context, S.dashBackupSection.tr),
              const SizedBox(height: 12),
              _buildBackupActions(context),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverdueBanner(BuildContext context) {
    if (controller.overdueCount.value == 0) return const SizedBox();
    return GestureDetector(
      onTap: () {
        if (Get.isRegistered<DigitalRegisterController>()) {
          Get.find<DigitalRegisterController>().setInitialFilter('OVERDUE');
        }
        Get.toNamed(AppRoutes.REGISTER);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.dangerLight,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: AppColors.danger, width: 1.0),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16.0),
              ),
              child: const Icon(
                Icons.warning_rounded,
                color: AppColors.danger,
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${controller.overdueCount} Overdue Orders",
                    style: const TextStyle(
                      color: AppColors.danger,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Tap to view",
                    style: TextStyle(
                      color: AppColors.danger,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: AppColors.danger, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildPrimaryActions(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 4,
            child: GestureDetector(
              onTap: () {
                HapticFeedback.heavyImpact();
                Get.bottomSheet(
                  const QuickEntrySheet(),
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                );
              },
              child: Container(
                padding: EdgeInsets.symmetric(
                  vertical: _responsiveSize(context, 18, 22, 26),
                  horizontal: _responsiveSize(context, 16, 20, 24),
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.textPrimary, AppColors.primaryDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16.0),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_circle_outline, color: Colors.white, size: _responsiveSize(context, 24, 28, 32)),
                    SizedBox(width: _responsiveSize(context, 8, 10, 12)),
                    Text(
                      S.quickActionNew.tr,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: _responsiveSize(context, 14, 17, 20),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(width: _responsiveSize(context, 10, 12, 14)),
          GestureDetector(
            onTap: () => Get.toNamed(AppRoutes.VOICE_ENTRY),
            child: Container(
              padding: EdgeInsets.symmetric(
                vertical: _responsiveSize(context, 18, 22, 26),
                horizontal: _responsiveSize(context, 16, 20, 24),
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: AppColors.border, width: 1.0),
                boxShadow: AppColors.cardShadow,
              ),
              child: Icon(Icons.mic_rounded, color: AppColors.accentGold, size: _responsiveSize(context, 28, 32, 36)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKarigarCard(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.WORKERS),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.whatsApp.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.whatsApp.withValues(alpha: 0.28)),
          boxShadow: AppColors.cardShadow,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.whatsApp.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.engineering_rounded,
                color: AppColors.whatsApp,
                size: _responsiveSize(context, 26, 28, 30),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.dashKarigarTitle.tr,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: _responsiveSize(context, 15, 16, 17),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    S.dashKarigarSub.tr,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: _responsiveSize(context, 12, 13, 14),
                      height: 1.35,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: AppColors.whatsApp,
              size: _responsiveSize(context, 24, 26, 28),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: TextStyle(
        color: AppColors.textMuted,
        fontSize: _responsiveSize(context, 11, 12, 14),
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      ),
    );
  }

  Widget _buildTodayFocus(BuildContext context) {
    if (controller.todayUrgentCount.value == 0) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: AppColors.border, width: 1.0),
          boxShadow: AppColors.cardShadow,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.successLight,
                borderRadius: BorderRadius.circular(16.0),
              ),
              child: const Icon(
                Icons.check_circle_outline,
                color: AppColors.success,
                size: 32,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.allClear.tr,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    S.allClearSub.tr,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        if (Get.isRegistered<DigitalRegisterController>()) {
          Get.find<DigitalRegisterController>().setInitialFilter('ALL');
        }
        Get.toNamed(AppRoutes.REGISTER);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: AppColors.border, width: 1.0),
          boxShadow: AppColors.cardShadow,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: controller.todayUrgentCount >= 3 ? AppColors.dangerLight : AppColors.warningLight,
                borderRadius: BorderRadius.circular(16.0),
              ),
              child: Text(
                controller.todayUrgentCount >= 3 ? "🔴" : "🟡",
                style: TextStyle(fontSize: _responsiveSize(context, 28, 32, 36)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.urgentOrders.tr.replaceAll('@n', '${controller.todayUrgentCount}'),
                    style: TextStyle(
                      color: controller.todayUrgentCount >= 3 ? AppColors.danger : AppColors.warning,
                      fontWeight: FontWeight.w700,
                      fontSize: _responsiveSize(context, 14, 16, 18),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    S.urgentSub.tr,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: AppColors.textSecondary,
              size: 28,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkloadGrid(BuildContext context) {
    return Obx(() => Column(
      children: [
        Row(
          children: [
            Expanded(child: _buildWorkloadCard(context, "✂️", S.statusCutting.tr, controller.cuttingCount.value, AppColors.warning)),
            const SizedBox(width: 12),
            Expanded(child: _buildWorkloadCard(context, "🪡", S.statusStitching.tr, controller.stitchingCount.value, AppColors.info)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildWorkloadCard(context, "👔", S.statusReady.tr, controller.readyCount.value, AppColors.success)),
            const SizedBox(width: 12),
            Expanded(child: _buildWorkloadCard(context, "📋", S.filterAll.tr, controller.totalCount, AppColors.textSecondary)),
          ],
        ),
      ],
    ));
  }

  Widget _buildWorkloadCard(BuildContext context, String emoji, String label, int count, Color color) {
    // Determine gradient colors and icon based on label
    LinearGradient gradient;
    IconData iconData;

    if (label.contains(S.statusCutting.tr)) {
      gradient = const LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: [AppColors.primary, AppColors.primaryLight],
      );
      iconData = Icons.content_cut;
    } else if (label.contains(S.statusStitching.tr)) {
      gradient = const LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: [AppColors.accentGold, AppColors.accentGoldLight],
      );
      iconData = Icons.straighten;
    } else if (label.contains(S.statusReady.tr)) {
      gradient = const LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: [AppColors.primary, AppColors.primaryLight],
      );
      iconData = Icons.checkroom;
    } else {
      gradient = const LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: [AppColors.accentGold, AppColors.accentGoldLight],
      );
      iconData = Icons.format_list_bulleted;
    }

    return GestureDetector(
      onTap: () {
        // Map labels to filters
        String filter = 'ALL';
        if (label.contains(S.statusCutting.tr)) {
          filter = 'CUTTING';
        } else if (label.contains(S.statusStitching.tr)) {
          filter = 'STITCHING';
        } else if (label.contains(S.statusReady.tr)) {
          filter = 'READY';
        }

        if (Get.isRegistered<DigitalRegisterController>()) {
          Get.find<DigitalRegisterController>().setInitialFilter(filter);
        }
        Get.toNamed(AppRoutes.REGISTER);
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: AppColors.border, width: 1.5),
          gradient: gradient,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Left side: Icon
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: Colors.white.withValues(alpha: 0.6), width: 2),
              ),
              child: Icon(
                iconData,
                color: Colors.white,
                size: _responsiveSize(context, 24, 28, 32),
              ),
            ),
            const SizedBox(width: 10),
            // Right side: Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      label,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: _responsiveSize(context, 14, 16, 18),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '$count',
                        style: TextStyle(
                          color: AppColors.surfaceSoft,
                          fontSize: _responsiveSize(context, 24, 28, 32),
                          fontWeight: FontWeight.w900,
                          height: 1,
                        ),
                      ),
                      SizedBox(width: _responsiveSize(context, 3, 4, 5)),
                      Padding(
                        padding: EdgeInsets.only(bottom: _responsiveSize(context, 3, 4, 5)),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            count == 1 ? S.suitCountSingle.tr : S.suitCountPlural.tr,
                            style: TextStyle(
                              color: AppColors.surfaceSoft.withValues(alpha: 0.8),
                              fontSize: _responsiveSize(context, 10, 12, 14),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinancialSection(BuildContext context) {
    return Obx(() => Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: AppColors.border, width: 1.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildFinancialCell(
              context,
              S.received.tr,
              controller.totalReceived.value,
              AppColors.success,
              Icons.arrow_downward,
              () {
                Get.bottomSheet(
                  ReceivedRevenueSheet(),
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                );
              },
            ),
          ),
          Container(
            width: 1,
            height: 50,
            color: AppColors.border,
          ),
          Expanded(
            child: _buildFinancialCell(
              context,
              S.pending.tr,
              controller.totalPending.value,
              AppColors.warning,
              Icons.access_time,
              () {
                Get.bottomSheet(
                  const OutstandingBalanceSheet(),
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                );
              },
            ),
          ),
        ],
      ),
    ));
  }

  Widget _buildFinancialCell(BuildContext context, String label, double amount, Color color, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: color, size: _responsiveSize(context, 13, 15, 17)),
                SizedBox(width: _responsiveSize(context, 4, 5, 6)),
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w700,
                    fontSize: _responsiveSize(context, 12, 13, 14),
                  ),
                ),
              ],
            ),
            SizedBox(height: _responsiveSize(context, 5, 6, 8)),
            Text(
              'Rs. ${_formatAmount(amount)}',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: _responsiveSize(context, 16, 18, 20),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackupActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            key: const Key('btn_dashboard_import'),
            onTap: () {
              HapticFeedback.mediumImpact();
              controller.importDataBackup();
            },
            child: Container(
              padding: EdgeInsets.symmetric(
                vertical: _responsiveSize(context, 16, 18, 20),
                horizontal: _responsiveSize(context, 12, 14, 16),
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
                boxShadow: AppColors.cardShadow,
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.file_download_outlined,
                    color: AppColors.statusCutting,
                    size: _responsiveSize(context, 24, 28, 32),
                  ),
                  SizedBox(height: _responsiveSize(context, 6, 8, 10)),
                  Text(
                    S.dashImportBtn.tr,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: _responsiveSize(context, 12, 13, 14),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    S.dashImportBtnSub.tr,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: _responsiveSize(context, 10, 11, 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(width: _responsiveSize(context, 10, 12, 14)),
        Expanded(
          child: GestureDetector(
            key: const Key('btn_dashboard_export'),
            onTap: () {
              HapticFeedback.mediumImpact();
              controller.openExportDialog();
            },
            child: Container(
              padding: EdgeInsets.symmetric(
                vertical: _responsiveSize(context, 16, 18, 20),
                horizontal: _responsiveSize(context, 12, 14, 16),
              ),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(16),
                boxShadow: AppColors.cardShadow,
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.backup_outlined,
                    color: Colors.white,
                    size: _responsiveSize(context, 24, 28, 32),
                  ),
                  SizedBox(height: _responsiveSize(context, 6, 8, 10)),
                  Text(
                    S.dashExportBtn.tr,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: _responsiveSize(context, 12, 13, 14),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    S.dashExportBtnSub.tr,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: _responsiveSize(context, 10, 11, 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _formatAmount(double value) {
    if (value >= 100000) return '${(value / 100000).toStringAsFixed(1)}L';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}k';
    return value.toStringAsFixed(0);
  }
}
