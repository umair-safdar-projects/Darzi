import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:darzis/data/models/customer_model.dart';
import 'package:darzis/data/models/measurement_model.dart';
import 'package:darzis/data/models/order_model.dart';
import 'package:darzis/l10n/app_strings.dart';
import 'package:darzis/presentation/widgets/worker_order_share_sheet.dart';

class WorkerShareCard extends StatelessWidget {
  const WorkerShareCard({
    super.key,
    required this.order,
    this.customer,
    this.measurement,
  });

  final OrderModel order;
  final CustomerModel? customer;
  final MeasurementModel? measurement;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.whatsApp.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () {
          Get.bottomSheet(
            WorkerOrderShareSheet(
              order: order,
              customer: customer,
              measurement: measurement,
            ),
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.whatsApp.withValues(alpha: 0.25)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.whatsApp.withValues(alpha: 0.15),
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
                      S.workerShareTitle.tr,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      S.workerShareCardSub.tr,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.whatsApp, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}
