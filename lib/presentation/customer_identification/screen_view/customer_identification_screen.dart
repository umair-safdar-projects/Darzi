import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:darzis/data/models/customer_model.dart';
import 'package:darzis/l10n/app_strings.dart';
import '../controller/customer_identification_controller.dart';

class CustomerIdentificationScreen extends GetView<CustomerIdentificationController> {
  const CustomerIdentificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(S.customerIdTitle.tr),
        centerTitle: true,
      ),
      body: Form(
        key: controller.formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 8),
            _buildSectionHeader(S.customerIdHeader.tr),
            const SizedBox(height: 24),

            _buildLabel(S.customerNameLabel.tr),
            const SizedBox(height: 8),
            TextFormField(
              controller: controller.nameController,
              textCapitalization: TextCapitalization.words,
              style: const TextStyle(color: AppColors.textMain, fontSize: 17),
              decoration: InputDecoration(
                hintText: S.customerNameEx.tr,
                prefixIcon: const Icon(Icons.person_outline, color: AppColors.textMuted),
              ),
              onChanged: controller.onNameChanged,
              validator: (v) => (v == null || v.trim().isEmpty) ? S.customerNameReq.tr : null,
            ),

            // Autocomplete suggestions panel
            Obx(() {
              if (controller.suggestions.isEmpty) return const SizedBox.shrink();
              return Container(
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: controller.suggestions
                      .map((c) => _buildSuggestionTile(c))
                      .toList(),
                ),
              );
            }),

            const SizedBox(height: 20),

            _buildLabel(S.customerPhoneLabel.tr),
            const SizedBox(height: 8),
            TextFormField(
              controller: controller.phoneController,
              keyboardType: TextInputType.phone,
              style: const TextStyle(color: AppColors.textMain, fontSize: 17),
              decoration: const InputDecoration(
                hintText: '+92 300 0000000',
                prefixIcon: Icon(Icons.phone_outlined, color: AppColors.textMuted),
              ),
              validator: (v) =>
                  (v == null || v.trim().length < 7) ? S.customerPhoneErr.tr : null,
            ),

            const SizedBox(height: 40),
            _buildConfirmButton(),

            const SizedBox(height: 16),
            Center(
              child: Text(
                S.customerAutoHint.tr,
                style: TextStyle(color: AppColors.textMuted.withValues(alpha: 0.6), fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textMain,
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        color: AppColors.textMuted,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildSuggestionTile(CustomerModel customer) {
    return InkWell(
      onTap: () => controller.selectSuggestion(customer),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.accentGold.withValues(alpha: 0.15),
              child: Text(
                customer.name.isNotEmpty ? customer.name[0].toUpperCase() : '?',
                style: const TextStyle(
                  color: AppColors.accentGold,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(customer.name,
                      style: const TextStyle(
                          color: AppColors.textMain,
                          fontWeight: FontWeight.w600)),
                  Text(customer.phone,
                      style: const TextStyle(
                          color: AppColors.textMuted, fontSize: 13)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios,
                size: 14, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }

  Widget _buildConfirmButton() {
    return Container(
      height: 58,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.accentGold, AppColors.accentBronze],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentGold.withValues(alpha: 0.4),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: controller.confirmAndProceed,
          child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.straighten, color: Colors.black, size: 20),
                const SizedBox(width: 10),
                Text(
                  S.startMeasurements.tr,
                  style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w800, fontSize: 15, letterSpacing: 1.2),
                ),
              ],
            ),
        ),
      ),
    );
  }
}
