import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:darzis/data/models/worker_model.dart';
import 'package:darzis/l10n/app_strings.dart';
import 'package:darzis/presentation/workers/controller/workers_controller.dart';

class WorkersScreen extends GetView<WorkersController> {
  const WorkersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(S.workersTitle.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => controller.showAddWorkerSheet(),
        backgroundColor: AppColors.whatsApp,
        icon: const Icon(Icons.person_add, color: Colors.white),
        label: Text(S.addWorkerBtn.tr, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
      body: Obx(() {
        final workers = controller.workers;

        if (workers.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(32),
            child: Center(
              child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.engineering_outlined, size: 64, color: AppColors.textMuted.withValues(alpha: 0.5)),
                const SizedBox(height: 16),
                Text(
                  S.workersEmptyTitle.tr,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  S.workersEmptySub.tr,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary, height: 1.5),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => controller.showAddWorkerSheet(),
                  icon: const Icon(Icons.add, color: Colors.white),
                  label: Text(S.addWorkerBtn.tr, style: const TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.whatsApp,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                ),
              ],
            ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
          itemCount: workers.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) => _WorkerCard(
            worker: workers[index],
            onEdit: () => controller.showAddWorkerSheet(worker: workers[index]),
            onDelete: () => _confirmDelete(context, workers[index]),
          ),
        );
      }),
    );
  }

  void _confirmDelete(BuildContext context, WorkerModel worker) {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(S.deleteWorkerTitle.tr, style: const TextStyle(color: AppColors.textPrimary)),
        content: Text(
          S.deleteWorkerConfirm.tr.replaceAll('@name', worker.name),
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text(S.cancelBtn.tr)),
          TextButton(
            onPressed: () {
              Get.back();
              controller.deleteWorker(worker);
            },
            child: Text(S.deleteBtn.tr, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _WorkerCard extends StatelessWidget {
  const _WorkerCard({
    required this.worker,
    required this.onEdit,
    required this.onDelete,
  });

  final WorkerModel worker;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.cardShadow,
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.whatsApp.withValues(alpha: 0.12),
            child: Text(
              worker.name.isNotEmpty ? worker.name[0].toUpperCase() : '?',
              style: const TextStyle(color: AppColors.whatsApp, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  worker.name,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.phone_outlined, size: 14, color: AppColors.textMuted),
                    const SizedBox(width: 6),
                    Text(worker.phone, style: const TextStyle(color: AppColors.textSecondary)),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined, color: AppColors.accentGold),
            tooltip: S.editWorkerTitle.tr,
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            tooltip: S.deleteWorkerTitle.tr,
          ),
        ],
      ),
    );
  }
}
