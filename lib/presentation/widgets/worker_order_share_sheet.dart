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
import 'package:darzis/data/services/karigar_receipt_share_service.dart';
import 'package:darzis/presentation/widgets/karigar_receipt_template.dart';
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
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    final workers = _storage.workersBox.values.toList();
    if (workers.length == 1) {
      _selectedWorker = workers.first;
    }
  }

  Future<void> _sendImageReceipt() async {
    if (_selectedWorker == null ||
        PhoneUtils.formatPakistaniNumber(_selectedWorker!.phone.trim()).isEmpty) {
      AppNotifier.error(S.workerShareSelectRequired.tr, S.workerShareSelectRequiredSub.tr);
      return;
    }

    setState(() => _sending = true);
    HapticFeedback.mediumImpact();

    final workerName = _selectedWorker!.name.trim();
    final orderNo = widget.order.orderNumber;

    try {
      await KarigarReceiptShareService.shareOrderImageToKarigar(
        order: widget.order,
        shopName: _storage.shopSettings.shopName,
        workerPhone: _selectedWorker!.phone,
        customer: widget.customer,
        measurement: widget.measurement,
        shareText: 'Karigar sheet — $orderNo ($workerName)',
      );
      if (mounted) Get.back();
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final workers = _storage.workersBox.values.toList();
    final screenHeight = MediaQuery.sizeOf(context).height;
    final photoCount =
        KarigarReceiptTemplate.validReferencePhotoPaths(widget.order.photoPaths).length;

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
                          child: const Icon(Icons.image_rounded, color: AppColors.whatsApp, size: 24),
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
                                S.workerShareImageSub.tr,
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.workerShareImagePreviewTitle.tr,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '• ${widget.order.orderNumber}',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                    ),
                    Text(
                      '• ${widget.order.suitType ?? 'Shalwar Kameez'}',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                    ),
                    if (photoCount > 0)
                      Text(
                        '• $photoCount ${S.designReferencePhotos.tr}',
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      ),
                    const SizedBox(height: 10),
                    Text(
                      S.workerShareImagePreviewHint.tr,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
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
                  onPressed: (_sending || _selectedWorker == null) ? null : _sendImageReceipt,
                  icon: _sending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.share_rounded, color: Colors.white),
                  label: Text(
                    S.workerShareImageBtn.tr,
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
