import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:darzis/core/routes/app_routes.dart';
import 'package:darzis/l10n/app_strings.dart';
import 'package:darzis/presentation/widgets/language_picker.dart';
import 'package:darzis/presentation/widgets/customer_selector_sheet.dart';
import '../controller/shop_settings_controller.dart';
import 'package:darzis/presentation/digital_register/controller/digital_register_controller.dart';

class ShopSettingsScreen extends StatelessWidget {
  const ShopSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shopController = Get.find<ShopSettingsController>();
    final registerController = Get.find<DigitalRegisterController>();
    
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(S.settingsTitle.tr),
        centerTitle: true,
      ),
      body: Form(
        key: shopController.formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // ── Language picker ────────────────────────────────────────────
            const LanguagePicker(),
            const SizedBox(height: 32),

            _buildSectionHeader(S.generalInfo.tr),
            const SizedBox(height: 16),
            _buildInputField(
              label: S.shopName.tr,
              controller: shopController.shopNameController,
              hint: S.shopNameHint.tr,
              icon: Icons.storefront,
            ),
            const SizedBox(height: 32),

            _buildSectionHeader(S.tailoringFees.tr),
            const SizedBox(height: 8),
            Text(
              S.tailoringFeesSub.tr,
              style: TextStyle(color: AppColors.textMuted.withValues(alpha: 0.8), fontSize: 13),
            ),
            const SizedBox(height: 24),

            _buildInputField(
              label: 'Shalwar Kameez',
              controller: shopController.kameezPriceController,
              hint: '1200',
              icon: Icons.money,
              isNumeric: true,
            ),
            const SizedBox(height: 16),
            _buildInputField(
              label: 'Pant Shirt',
              controller: shopController.pantShirtPriceController,
              hint: '1500',
              icon: Icons.money,
              isNumeric: true,
            ),
            const SizedBox(height: 16),
            _buildInputField(
              label: 'Coat Suit',
              controller: shopController.coatSuitPriceController,
              hint: '2500',
              icon: Icons.money,
              isNumeric: true,
            ),
            const SizedBox(height: 16),
            _buildInputField(
              label: 'Sherwani',
              controller: shopController.sherwaniPriceController,
              hint: '3000',
              icon: Icons.money,
              isNumeric: true,
            ),

            const SizedBox(height: 40),
            _buildDivider(),
            const SizedBox(height: 24),
            _buildSectionHeader('Customization'),
            const SizedBox(height: 16),
            _buildWhatsAppTemplatesButton(),

            const SizedBox(height: 40),
            _buildDivider(),
            const SizedBox(height: 24),
            _buildSectionHeader('Backup & Restore'),
            const SizedBox(height: 16),
            _buildBackupButtons(registerController),

            const SizedBox(height: 40),
            _buildSaveButton(shopController),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title.toUpperCase(),
      style: const TextStyle(
        color: AppColors.accentGold,
        fontSize: 12,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isNumeric = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
          style: const TextStyle(color: AppColors.textMain, fontSize: 17),
          decoration: InputDecoration(hintText: hint, prefixIcon: Icon(icon, color: AppColors.textMuted)),
          validator: (v) {
            if (v == null || v.trim().isEmpty) return S.requiredField.tr;
            if (isNumeric && double.tryParse(v) == null) return S.mustBeNumber.tr;
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildWhatsAppTemplatesButton() {
    return InkWell(
      onTap: () => Get.toNamed(AppRoutes.WHATSAPP_TEMPLATES),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
          boxShadow: AppColors.cardShadow,
        ),
        child: const Row(
          children: [
            Icon(Icons.message_rounded, color: AppColors.whatsApp, size: 24),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('WhatsApp Templates', style: TextStyle(color: AppColors.textMain, fontWeight: FontWeight.bold, fontSize: 16)),
                  SizedBox(height: 4),
                  Text('Edit messages sent to customers', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 1,
      color: AppColors.border.withValues(alpha: 0.5),
    );
  }

  Widget _buildBackupButtons(DigitalRegisterController registerController) {
    return Column(
      children: [
        _buildActionButton(
          label: 'Voice Entry',
          icon: Icons.mic_rounded,
          color: AppColors.accentGold,
          onTap: () => Get.toNamed(AppRoutes.VOICE_ENTRY),
        ),
        const SizedBox(height: 12),
        _buildActionButton(
          label: 'Full Order Wizard',
          icon: Icons.assessment,
          color: AppColors.statusStitching,
          onTap: () => Get.bottomSheet(
            const CustomerSelectorSheet(),
            isScrollControlled: true,
          ),
        ),
        const SizedBox(height: 12),
        _buildActionButton(
          label: 'Export Backup',
          icon: Icons.backup,
          color: AppColors.statusReady,
          onTap: () => registerController.exportBackup(),
        ),
        const SizedBox(height: 12),
        _buildActionButton(
          label: 'Import Backup',
          icon: Icons.restore,
          color: AppColors.statusCutting,
          onTap: () => registerController.importBackup(),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            Icon(Icons.arrow_forward_ios, color: color.withValues(alpha: 0.6), size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton(ShopSettingsController controller) {
    return Container(
      height: 58,
      decoration: BoxDecoration(
        color: AppColors.accentGold,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: AppColors.accentGold.withValues(alpha: 0.4), blurRadius: 18, offset: const Offset(0, 6)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: controller.saveSettings,
          child: Center(
            child: Text(
              S.saveSettings.tr,
              style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w800, fontSize: 15, letterSpacing: 1.2),
            ),
          ),
        ),
      ),
    );
  }
}
