import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:darzis/core/utils/app_notifier.dart';
import 'package:darzis/core/utils/phone_utils.dart';
import 'package:darzis/data/models/worker_model.dart';
import 'package:darzis/data/providers/local_storage_service.dart';
import 'package:darzis/l10n/app_strings.dart';
import 'package:darzis/presentation/workers/controller/workers_controller.dart';

class AddWorkerSheet extends StatefulWidget {
  const AddWorkerSheet({super.key, this.worker});

  final WorkerModel? worker;

  @override
  State<AddWorkerSheet> createState() => _AddWorkerSheetState();
}

class _AddWorkerSheetState extends State<AddWorkerSheet> {
  final _storage = Get.find<LocalStorageService>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;

  bool get _isEdit => widget.worker != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      _nameCtrl.text = widget.worker!.name;
      _phoneCtrl.text = widget.worker!.phone;
    }
  }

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
    final phone = PhoneUtils.formatPakistaniNumber(_phoneCtrl.text.trim());

    final duplicate = _storage.workersBox.values.where((w) {
      if (w.id == widget.worker?.id) return false;
      return PhoneUtils.formatPakistaniNumber(w.phone.trim()) == phone;
    }).toList();

    if (duplicate.isNotEmpty) {
      setState(() => _isSaving = false);
      AppNotifier.warning(S.workerDuplicatePhone.tr, duplicate.first.name);
      return;
    }

    final worker = widget.worker ?? WorkerModel();
    if (!_isEdit) {
      worker.id = DateTime.now().millisecondsSinceEpoch.toString();
      worker.assignedOrderIds = [];
      worker.completedTasksToday = 0;
      worker.isSynced = false;
    }
    worker.name = name;
    worker.phone = phone;

    await _storage.workersBox.put(worker.id, worker);

    if (Get.isRegistered<WorkersController>()) {
      Get.find<WorkersController>().fetchWorkers();
    }

    if (mounted) Get.back();
    AppNotifier.success(
      _isEdit ? S.workerUpdated.tr : S.workerAdded.tr,
      name,
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final keyboardOpen = media.viewInsets.bottom > 0;

    return Container(
      constraints: BoxConstraints(maxHeight: media.size.height * 0.75),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 150),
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
                        color: AppColors.whatsApp.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.engineering_rounded, color: AppColors.whatsApp, size: 26),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isEdit ? S.editWorkerTitle.tr : S.addWorkerTitle.tr,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (!keyboardOpen) ...[
                            const SizedBox(height: 4),
                            Text(
                              S.addWorkerSub.tr,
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
                  decoration: InputDecoration(
                    labelText: S.workerNameLabel.tr,
                    hintText: S.workerNameHint.tr,
                    prefixIcon: const Icon(Icons.person_outline, color: AppColors.textMuted),
                    filled: true,
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? S.workerNameRequired.tr : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  maxLength: PhoneUtils.maxPakistaniDigits,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: S.workerPhoneLabel.tr,
                    hintText: S.phoneHintPk.tr,
                    counterText: '',
                    prefixIcon: const Icon(Icons.phone_outlined, color: AppColors.textMuted),
                    filled: true,
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (v) => PhoneUtils.validatePakistaniPhone(
                    v,
                    requiredMessage: S.phoneRequired.tr,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.whatsApp,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text(
                            _isEdit ? S.saveWorkerBtn.tr : S.addWorkerBtn.tr,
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
