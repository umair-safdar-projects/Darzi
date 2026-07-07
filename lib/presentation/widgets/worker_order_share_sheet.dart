import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:darzis/core/utils/app_notifier.dart';
import 'package:darzis/core/utils/phone_utils.dart';
import 'package:darzis/data/models/order_model.dart';
import 'package:darzis/data/models/customer_model.dart';
import 'package:darzis/data/models/measurement_model.dart';
import 'package:darzis/data/models/worker_model.dart';
import 'package:darzis/data/providers/local_storage_service.dart';
import 'package:darzis/core/routes/app_routes.dart';
import 'package:darzis/data/services/worker_order_share_service.dart';
import 'package:darzis/data/services/whatsapp_template_service.dart';
import 'package:darzis/l10n/app_strings.dart';

class WorkerOrderShareSheet extends StatefulWidget {
  const WorkerOrderShareSheet({
    super.key,
    required this.order,
    this.customer,
    this.measurement,
  });

  final OrderModel order;
  final CustomerModel? customer;
  final MeasurementModel? measurement;

  @override
  State<WorkerOrderShareSheet> createState() => _WorkerOrderShareSheetState();
}

class _WorkerOrderShareSheetState extends State<WorkerOrderShareSheet> {
  final _storage = Get.find<LocalStorageService>();
  WorkerModel? _selectedWorker;
  late final String _message;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _message = WorkerOrderShareService.buildWorkSheet(
      order: widget.order,
      shopName: _storage.shopSettings.shopName,
      customer: widget.customer,
      measurement: widget.measurement,
    );

    final workers = _storage.workersBox.values.toList();
    if (workers.length == 1) {
      _selectedWorker = workers.first;
    }
  }

  Future<void> _send() async {
    if (_selectedWorker == null ||
        PhoneUtils.formatPakistaniNumber(_selectedWorker!.phone.trim()).isEmpty) {
      AppNotifier.error(S.workerShareSelectRequired.tr, S.workerShareSelectRequiredSub.tr);
      return;
    }

    setState(() => _sending = true);
    HapticFeedback.mediumImpact();

    final phone = PhoneUtils.formatPakistaniNumber(_selectedWorker!.phone.trim());

    try {
      await WhatsAppTemplateService.launch(phone, _message);
      if (mounted) Get.back();
    } catch (_) {
      AppNotifier.error(S.couldNotOpenWhatsApp.tr, S.whatsAppNotFound.tr);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final workers = _storage.workersBox.values.toList();
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Container(
      constraints: BoxConstraints(
        maxHeight: screenHeight * 0.88,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 5,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 12, 4),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.whatsApp.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.engineering_rounded, color: AppColors.whatsApp, size: 24),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                S.workerShareTitle.tr,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                S.workerShareSub.tr,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Get.back(),
                          icon: const Icon(Icons.close, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    child: workers.isEmpty
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.amber.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.amber.shade300),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(Icons.info_outline_rounded, color: Colors.amber.shade800, size: 20),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        S.workerShareEmptyHint.tr,
                                        style: TextStyle(
                                          color: Colors.amber.shade900,
                                          fontSize: 13,
                                          height: 1.4,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              OutlinedButton.icon(
                                onPressed: () async {
                                  await Get.toNamed(AppRoutes.WORKERS);
                                  if (mounted) {
                                    final updated = _storage.workersBox.values.toList();
                                    setState(() {
                                      if (updated.length == 1) {
                                        _selectedWorker = updated.first;
                                      }
                                    });
                                  }
                                },
                                icon: const Icon(Icons.add, size: 18),
                                label: Text(S.workerShareGoAdd.tr),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.whatsApp,
                                  side: BorderSide(color: AppColors.whatsApp.withValues(alpha: 0.5)),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                ),
                              ),
                            ],
                          )
                        : DropdownButtonFormField<WorkerModel>(
                            value: _selectedWorker,
                            isExpanded: true,
                            hint: Text(S.workerShareDropdownHint.tr),
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.person_outline, color: AppColors.textSecondary),
                              filled: true,
                              fillColor: AppColors.surface,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: AppColors.border),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: AppColors.border),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: AppColors.primary),
                              ),
                            ),
                            items: workers
                                .map(
                                  (worker) => DropdownMenuItem<WorkerModel>(
                                    value: worker,
                                    child: Text('${worker.name} (${worker.phone})'),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) => setState(() => _selectedWorker = val),
                          ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    _message,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      height: 1.45,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: (_sending || _selectedWorker == null) ? null : _send,
                  icon: _sending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.send_rounded, color: Colors.white),
                  label: Text(
                    S.workerShareSendBtn.tr,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.whatsApp,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
