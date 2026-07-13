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
import 'package:darzis/presentation/widgets/bento_tile.dart';
import 'package:darzis/l10n/app_strings.dart';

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
                  borderRadius: BorderRadius.circular(AppColors.bentoRadius),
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
                          fontWeight: FontWeight.w800,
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
                          fontWeight: FontWeight.w500,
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
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: BentoTile(
              padding: EdgeInsets.zero,
              radius: AppColors.bentoRadius,
              onTap: () => Get.toNamed(AppRoutes.SHOP_SETTINGS),
              child: SizedBox(
                width: 48,
                height: 48,
                child: Icon(
                  Icons.settings_outlined,
                  color: AppColors.primary,
                  size: _responsiveSize(context, 20, 24, 28),
                ),
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        onRefresh: () async => controller.refreshAll(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: ListView(
            children: [
              Obx(() => _buildOverdueBanner(context)),
              const SizedBox(height: AppColors.bentoGap),
              _buildHeroBentoRow(context),
              const SizedBox(height: AppColors.bentoGap),
              _buildKarigarCard(context),
              const SizedBox(height: 20),
              const BentoSectionLabel("Today's Focus"),
              Obx(() => _buildTodayFocus(context)),
              const SizedBox(height: 20),
              const BentoSectionLabel('Workload Overview'),
              _buildWorkloadBento(context),
              const SizedBox(height: 20),
              const BentoSectionLabel('Quick Stats'),
              _buildFinancialSection(context),
              const SizedBox(height: 20),
              BentoSectionLabel(S.dashBackupSection.tr),
              _buildBackupActions(context),
              const SizedBox(height: 120),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverdueBanner(BuildContext context) {
    if (controller.overdueCount.value == 0) return const SizedBox();
    return BentoTile(
      onTap: () {
        if (Get.isRegistered<DigitalRegisterController>()) {
          Get.find<DigitalRegisterController>().setInitialFilter('OVERDUE');
        }
        Get.toNamed(AppRoutes.REGISTER);
      },
      color: AppColors.dangerLight,
      borderColor: AppColors.danger.withValues(alpha: 0.5),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.warning_rounded, color: AppColors.danger, size: 28),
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
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tap to view',
                  style: TextStyle(
                    color: AppColors.danger.withValues(alpha: 0.8),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, color: AppColors.danger, size: 18),
        ],
      ),
    );
  }

  Widget _buildHeroBentoRow(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 3,
            child: BentoTile(
              onTap: () {
                HapticFeedback.heavyImpact();
                Get.bottomSheet(
                  const QuickEntrySheet(),
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                );
              },
              gradient: AppColors.cobaltCoralGradient,
              borderColor: AppColors.primary.withValues(alpha: 0.4),
              padding: EdgeInsets.symmetric(
                vertical: _responsiveSize(context, 20, 24, 28),
                horizontal: _responsiveSize(context, 16, 20, 24),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_circle_outline,
                    color: Colors.white,
                    size: _responsiveSize(context, 24, 28, 32),
                  ),
                  SizedBox(width: _responsiveSize(context, 8, 10, 12)),
                  Text(
                    S.quickActionNew.tr,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: _responsiveSize(context, 14, 17, 20),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppColors.bentoGap),
          BentoTile(
            onTap: () => Get.toNamed(AppRoutes.VOICE_ENTRY),
            padding: EdgeInsets.symmetric(
              vertical: _responsiveSize(context, 20, 24, 28),
              horizontal: _responsiveSize(context, 16, 18, 20),
            ),
            child: Icon(
              Icons.mic_rounded,
              color: AppColors.accentCoral,
              size: _responsiveSize(context, 28, 32, 36),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKarigarCard(BuildContext context) {
    return BentoTile(
      onTap: () => Get.toNamed(AppRoutes.WORKERS),
      color: AppColors.surface,
      borderColor: AppColors.whatsApp.withValues(alpha: 0.3),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.whatsApp.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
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
                    fontWeight: FontWeight.w500,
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
    );
  }

  Widget _buildTodayFocus(BuildContext context) {
    if (controller.todayUrgentCount.value == 0) {
      return BentoTile(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.successLight,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.check_circle_outline, color: AppColors.success, size: 32),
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
                      fontWeight: FontWeight.w800,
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
                      fontWeight: FontWeight.w500,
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

    return BentoTile(
      onTap: () {
        if (Get.isRegistered<DigitalRegisterController>()) {
          Get.find<DigitalRegisterController>().setInitialFilter('ALL');
        }
        Get.toNamed(AppRoutes.REGISTER);
      },
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: controller.todayUrgentCount >= 3
                  ? AppColors.dangerLight
                  : AppColors.warningLight,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              controller.todayUrgentCount >= 3 ? '🔴' : '🟡',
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
                    color: controller.todayUrgentCount >= 3
                        ? AppColors.danger
                        : AppColors.warning,
                    fontWeight: FontWeight.w800,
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
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.textSecondary, size: 28),
        ],
      ),
    );
  }

  Widget _buildWorkloadBento(BuildContext context) {
    return Obx(() => Column(
          children: [
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 3,
                    child: _buildWorkloadCard(
                      context,
                      S.statusCutting.tr,
                      controller.cuttingCount.value,
                      AppColors.primary,
                      AppColors.infoLight,
                      Icons.content_cut,
                    ),
                  ),
                  const SizedBox(width: AppColors.bentoGap),
                  Expanded(
                    flex: 2,
                    child: _buildWorkloadCard(
                      context,
                      S.statusStitching.tr,
                      controller.stitchingCount.value,
                      AppColors.statusStitching,
                      AppColors.accentCoralSurface,
                      Icons.straighten,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppColors.bentoGap),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 2,
                    child: _buildWorkloadCard(
                      context,
                      S.statusReady.tr,
                      controller.readyCount.value,
                      AppColors.statusReady,
                      AppColors.primarySurface,
                      Icons.checkroom,
                    ),
                  ),
                  const SizedBox(width: AppColors.bentoGap),
                  Expanded(
                    flex: 3,
                    child: _buildWorkloadCard(
                      context,
                      S.filterAll.tr,
                      controller.totalCount,
                      AppColors.primaryDark,
                      AppColors.surfaceVariant,
                      Icons.format_list_bulleted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ));
  }

  Widget _buildWorkloadCard(
    BuildContext context,
    String label,
    int count,
    Color accentColor,
    Color iconBackground,
    IconData iconData,
  ) {
    return BentoTile(
      onTap: () {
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
      color: AppColors.surface,
      borderColor: AppColors.border,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: accentColor.withValues(alpha: 0.15)),
            ),
            child: Icon(
              iconData,
              color: accentColor,
              size: _responsiveSize(context, 22, 26, 30),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: _responsiveSize(context, 12, 13, 14),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$count',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: _responsiveSize(context, 28, 32, 36),
                  fontWeight: FontWeight.w900,
                  height: 1,
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  count == 1 ? S.suitCountSingle.tr : S.suitCountPlural.tr,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: _responsiveSize(context, 10, 11, 12),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialSection(BuildContext context) {
    return Obx(() => BentoTile(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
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
              Container(width: 1, height: 56, color: AppColors.border),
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

  Widget _buildFinancialCell(
    BuildContext context,
    String label,
    double amount,
    Color color,
    IconData icon,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8),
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
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w600,
                    fontSize: _responsiveSize(context, 12, 13, 14),
                  ),
                ),
              ],
            ),
            SizedBox(height: _responsiveSize(context, 8, 10, 12)),
            Text(
              'Rs. ${_formatAmount(amount)}',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: _responsiveSize(context, 18, 22, 26),
                fontWeight: FontWeight.w800,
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
          child: BentoTile(
            onTap: () {
              HapticFeedback.mediumImpact();
              controller.importDataBackup();
            },
            padding: EdgeInsets.symmetric(
              vertical: _responsiveSize(context, 18, 20, 22),
              horizontal: _responsiveSize(context, 12, 14, 16),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.file_download_outlined,
                  color: AppColors.warning,
                  size: _responsiveSize(context, 24, 28, 32),
                ),
                SizedBox(height: _responsiveSize(context, 8, 10, 12)),
                Text(
                  S.dashImportBtn.tr,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w800,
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
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppColors.bentoGap),
        Expanded(
          child: BentoTile(
            onTap: () {
              HapticFeedback.mediumImpact();
              controller.openExportDialog();
            },
            gradient: AppColors.cobaltCoralGradient,
            borderColor: AppColors.primary.withValues(alpha: 0.4),
            padding: EdgeInsets.symmetric(
              vertical: _responsiveSize(context, 18, 20, 22),
              horizontal: _responsiveSize(context, 12, 14, 16),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.backup_outlined,
                  color: Colors.white,
                  size: _responsiveSize(context, 24, 28, 32),
                ),
                SizedBox(height: _responsiveSize(context, 8, 10, 12)),
                Text(
                  S.dashExportBtn.tr,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: _responsiveSize(context, 12, 13, 14),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  S.dashExportBtnSub.tr,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: _responsiveSize(context, 10, 11, 12),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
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
