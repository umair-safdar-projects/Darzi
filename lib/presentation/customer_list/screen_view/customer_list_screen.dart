import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:darzis/l10n/app_strings.dart';
import 'package:darzis/presentation/widgets/bento_tile.dart';
import '../controller/customer_list_controller.dart';
import 'package:darzis/data/models/customer_model.dart';

class CustomerListScreen extends GetView<CustomerListController> {
  const CustomerListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(S.customerListTitle.tr, style: const TextStyle(fontWeight: FontWeight.w800)),
        centerTitle: false,
        actions: [
          Obx(() => Padding(
                padding: const EdgeInsets.only(right: 16),
                child: BentoTile(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: Text(
                    S.totalLabel.tr.replaceAll('@count', '${controller.allCustomers.length}'),
                    style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 12),
                  ),
                ),
              )),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: _buildSearchBento(),
          ),
          const SizedBox(height: AppColors.bentoGap),
          Expanded(child: _buildCustomerBentoGrid()),
        ],
      ),
    );
  }

  Widget _buildSearchBento() {
    return BentoTile(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: TextField(
        onChanged: controller.searchCustomers,
        style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          hintText: S.customerSearchHint.tr,
          hintStyle: TextStyle(color: AppColors.textMuted.withValues(alpha: 0.7)),
          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
          filled: true,
          fillColor: AppColors.surfaceSoft,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Widget _buildCustomerBentoGrid() {
    return Obx(() {
      if (controller.filteredCustomers.isEmpty) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: BentoTile(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.groups_rounded, size: 56, color: AppColors.primary.withValues(alpha: 0.35)),
                const SizedBox(height: 16),
                Text(S.noCustomers.tr, style: const TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w600)),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: controller.showAddCustomerSheet,
                  icon: const Icon(Icons.person_add_rounded),
                  label: Text(S.addCustomerBtn.tr),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppColors.bentoRadius)),
                  ),
                ),
              ],
            ),
          ),
        );
      }

      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
        children: _buildAsymmetricCustomerGrid(controller.filteredCustomers),
      );
    });
  }

  List<Widget> _buildAsymmetricCustomerGrid(List<CustomerModel> customers) {
    final widgets = <Widget>[];
    int i = 0;

    while (i < customers.length) {
      if (i % 6 == 0) {
        widgets.add(_CustomerBentoCard(customer: customers[i], featured: true));
        widgets.add(const SizedBox(height: AppColors.bentoGap));
        i++;
        continue;
      }

      final left = customers[i];
      final right = i + 1 < customers.length ? customers[i + 1] : null;

      widgets.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: right == null ? 1 : 3,
                child: _CustomerBentoCard(customer: left, compact: right != null),
              ),
              if (right != null) ...[
                const SizedBox(width: AppColors.bentoGap),
                Expanded(
                  flex: 2,
                  child: _CustomerBentoCard(customer: right, compact: true),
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

class _CustomerBentoCard extends StatelessWidget {
  const _CustomerBentoCard({
    required this.customer,
    this.featured = false,
    this.compact = false,
  });

  final CustomerModel customer;
  final bool featured;
  final bool compact;

  CustomerListController get controller => Get.find<CustomerListController>();

  @override
  Widget build(BuildContext context) {
    final isVip = controller.isVipCustomer(customer.id);

    return Dismissible(
      key: Key(customer.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: AppColors.accentCoral,
          borderRadius: BorderRadius.circular(AppColors.bentoRadius),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.white, size: 28),
      ),
      confirmDismiss: (direction) async {
        return await Get.dialog<bool>(
          AlertDialog(
            backgroundColor: AppColors.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppColors.bentoRadius)),
            title: Text(S.deleteProfile.tr, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800)),
            content: Text(
              S.deleteConfirm.tr.replaceAll('@name', customer.name),
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            actions: [
              TextButton(onPressed: () => Get.back(result: false), child: Text(S.cancelBtn.tr)),
              TextButton(
                onPressed: () => Get.back(result: true),
                child: Text(S.deleteBtn.tr, style: const TextStyle(color: AppColors.accentCoral)),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) => controller.deleteCustomerProfile(customer.id),
      child: BentoTile(
        onTap: () => controller.openCustomerProfile(customer.id),
        padding: EdgeInsets.all(featured ? 20 : (compact ? 14 : 16)),
        borderColor: isVip ? AppColors.accentCoral.withValues(alpha: 0.4) : AppColors.border,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: featured ? 28 : (compact ? 20 : 24),
                  backgroundColor: isVip ? AppColors.accentCoralSurface : AppColors.primarySurface,
                  backgroundImage: (customer.profileImagePath != null && customer.profileImagePath!.isNotEmpty)
                      ? FileImage(File(customer.profileImagePath!))
                      : null,
                  child: (customer.profileImagePath == null || customer.profileImagePath!.isEmpty)
                      ? Text(
                          customer.name.isNotEmpty ? customer.name[0].toUpperCase() : '?',
                          style: TextStyle(
                            color: isVip ? AppColors.accentCoral : AppColors.primary,
                            fontWeight: FontWeight.w900,
                            fontSize: featured ? 22 : 16,
                          ),
                        )
                      : null,
                ),
                const Spacer(),
                if (isVip)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: AppColors.cobaltCoralGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text('VIP', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900)),
                  ),
              ],
            ),
            SizedBox(height: featured ? 16 : 12),
            Text(
              customer.name,
              maxLines: featured ? 2 : 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w900,
                fontSize: featured ? 18 : (compact ? 14 : 16),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              customer.phone,
              style: TextStyle(color: AppColors.textMuted, fontSize: compact ? 11 : 13, fontWeight: FontWeight.w600),
            ),
            if (featured || !compact) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => controller.launchWhatsApp(customer),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.successLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.chat_bubble_rounded, color: AppColors.whatsApp, size: 20),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.primarySurface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.arrow_forward_rounded, color: AppColors.primary, size: 20),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
