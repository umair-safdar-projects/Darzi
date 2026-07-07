import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:darzis/core/utils/app_notifier.dart';
import 'package:darzis/core/utils/phone_utils.dart';
import 'package:darzis/data/models/customer_model.dart';
import 'package:darzis/data/providers/local_storage_service.dart';
import 'package:darzis/l10n/app_strings.dart';
import 'package:darzis/presentation/customer_list/controller/customer_list_controller.dart';

class AddCustomerSheet extends StatefulWidget {
  const AddCustomerSheet({super.key});

  @override
  State<AddCustomerSheet> createState() => _AddCustomerSheetState();
}

class _AddCustomerSheetState extends State<AddCustomerSheet> {
  final _storage = Get.find<LocalStorageService>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    HapticFeedback.lightImpact();

    final name = _nameCtrl.text.trim();
    final rawPhone = _phoneCtrl.text.trim();
    final formattedPhone =
    rawPhone.isEmpty ? '' : PhoneUtils.formatPakistaniNumber(rawPhone);

    if (formattedPhone.isNotEmpty) {
      final duplicate = _storage.customersBox.values.where((c) {
        if (c.phone.trim().isEmpty) return false;
        return PhoneUtils.formatPakistaniNumber(c.phone.trim()) == formattedPhone;
      }).toList();
      if (duplicate.isNotEmpty) {
        setState(() => _isSaving = false);
        AppNotifier.warning(
          S.customerDuplicatePhone.tr,
          duplicate.first.name,
        );
        return;
      }
    }

    final now = DateTime.now();
    final id = now.millisecondsSinceEpoch.toString();
    final customer = CustomerModel()
      ..id = id
      ..name = name
      ..phone = formattedPhone
      ..createdAt = now
      ..isSynced = false;

    await _storage.customersBox.put(id, customer);

    CustomerListController.refreshIfRegistered();

    if (mounted) Get.back();
    AppNotifier.success(
      S.customerAddedSuccess.tr,
      name,
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final keyboardOpen = media.viewInsets.bottom > 0;

    return Container(
      // Let the sheet scale dynamically up to 75% of screen height max
      constraints: BoxConstraints(
        maxHeight: media.size.height * 0.75,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        // Push the container up cleanly by exactly the keyboard height
        padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Form(
            key: _formKey,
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
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.person_add_outlined,
                        color: AppColors.primary,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            S.addCustomerTitle.tr,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (!keyboardOpen) ...[
                            const SizedBox(height: 4),
                            Text(
                              S.addCustomerSub.tr,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _nameCtrl,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  onFieldSubmitted: (_) => FocusScope.of(context).nextFocus(),
                  style: const TextStyle(color: AppColors.textMain, fontSize: 16),
                  decoration: InputDecoration(
                    labelText: S.customerNameLabel.tr,
                    hintText: S.customerNameEx.tr,
                    prefixIcon: const Icon(Icons.person_outline, color: AppColors.textMuted),
                    filled: true,
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                  validator: (v) =>
                  (v == null || v.trim().isEmpty) ? S.customerNameReq.tr : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  maxLength: PhoneUtils.maxPakistaniDigits,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onFieldSubmitted: (_) => _save(),
                  style: const TextStyle(color: AppColors.textMain, fontSize: 16),
                  decoration: InputDecoration(
                    labelText: S.customerPhoneLabel.tr,
                    hintText: S.customerPhoneOptional.tr,
                    counterText: '',
                    prefixIcon: const Icon(Icons.phone_outlined, color: AppColors.textMuted),
                    filled: true,
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return null;
                    return PhoneUtils.validatePakistaniPhone(v);
                  },
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                        : Text(
                      S.addCustomerBtn.tr,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}