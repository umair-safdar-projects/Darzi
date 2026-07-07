import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:darzis/l10n/app_strings.dart';
import '../controller/customer_list_controller.dart';
import 'package:darzis/data/models/customer_model.dart';

class CustomerListScreen extends GetView<CustomerListController> {
  const CustomerListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(S.customerListTitle.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: false,
        actions: [
          Obx(() => Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
          boxShadow: AppColors.cardShadow,
                ),
                child: Text(
                  S.totalLabel.tr.replaceAll('@count', '${controller.allCustomers.length}'),
                  style: const TextStyle(color: AppColors.accentGold, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ),
          )),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(child: _buildCustomerList()),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 65,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: TextField(
        onChanged: controller.searchCustomers,
        style: const TextStyle(color: AppColors.textMain),
        decoration: InputDecoration(
          hintText: S.customerSearchHint.tr,
          hintStyle: TextStyle(color: AppColors.textMuted.withValues(alpha: 0.6)),
          prefixIcon: const Icon(Icons.search, color: AppColors.textMuted),
          filled: true,
          fillColor: AppColors.surface,
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildCustomerList() {
    return Obx(() {
      if (controller.filteredCustomers.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.people_outline, size: 56, color: AppColors.textMuted.withValues(alpha: 0.4)),
                const SizedBox(height: 16),
                Text(S.noCustomers.tr, style: const TextStyle(color: AppColors.textMuted)),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: controller.showAddCustomerSheet,
                  icon: const Icon(Icons.person_add_outlined),
                  label: Text(S.addCustomerBtn.tr),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                ),
              ],
            ),
          ),
        );
      }
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: controller.filteredCustomers.length,
        itemBuilder: (context, index) {
          final customer = controller.filteredCustomers[index];
          return _buildCustomerCard(customer);
        },
      );
    });
  }

  Widget _buildCustomerCard(CustomerModel customer) {
    final isVip = controller.isVipCustomer(customer.id);

    return Dismissible(
      key: Key(customer.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        return await Get.dialog<bool>(
          AlertDialog(
            backgroundColor: AppColors.surface,
            title: Text(S.deleteProfile.tr, style: const TextStyle(color: AppColors.textMain)),
            content: Text(S.deleteConfirm.tr.replaceAll('@name', customer.name), style: const TextStyle(color: AppColors.textMuted)),
            actions: [
              TextButton(onPressed: () => Get.back(result: false), child: Text(S.cancelBtn.tr, style: const TextStyle(color: AppColors.textMuted))),
              TextButton(onPressed: () => Get.back(result: true),  child: Text(S.deleteBtn.tr,  style: const TextStyle(color: Colors.red))),
            ],
          ),
        );
      },
      onDismissed: (_) {
        controller.deleteCustomerProfile(customer.id);
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          onTap: () => controller.openCustomerProfile(customer.id),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: isVip
                      ? AppColors.accentGold.withValues(alpha: 0.2)
                      : AppColors.background,
                  backgroundImage: (customer.profileImagePath != null &&
                          customer.profileImagePath!.isNotEmpty)
                      ? FileImage(File(customer.profileImagePath!))
                      : null,
                  child: (customer.profileImagePath == null ||
                          customer.profileImagePath!.isEmpty)
                      ? Text(
                          customer.name.isNotEmpty
                              ? customer.name[0].toUpperCase()
                              : '?',
                          style: TextStyle(
                            color: isVip
                                ? AppColors.accentGold
                                : AppColors.textMain,
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              customer.name,
                              style: const TextStyle(
                                color: AppColors.textMain,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isVip)
                            Container(
                              margin: const EdgeInsets.only(left: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.accentGold.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: AppColors.accentGold.withValues(alpha: 0.5)),
                              ),
                              child: const Text(
                                'VIP',
                                style: TextStyle(
                                  color: AppColors.accentGold,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        customer.phone,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => controller.launchWhatsApp(customer),
                  icon: const Icon(Icons.chat_bubble_outline, color: AppColors.whatsApp),
                  tooltip: 'WhatsApp',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
