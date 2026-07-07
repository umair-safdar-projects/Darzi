import 'package:get/get.dart';
import 'package:darzis/data/models/worker_model.dart';
import 'package:darzis/data/providers/local_storage_service.dart';
import 'package:darzis/core/utils/app_notifier.dart';
import 'package:darzis/l10n/app_strings.dart';
import 'package:darzis/presentation/widgets/add_worker_sheet.dart';

class WorkersController extends GetxController {
  final LocalStorageService _storage = Get.find<LocalStorageService>();

  var workers = <WorkerModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchWorkers();
  }

  void fetchWorkers() {
    final list = _storage.workersBox.values.toList();
    list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    workers.value = list;
  }

  void showAddWorkerSheet({WorkerModel? worker}) {
    Get.bottomSheet(
      AddWorkerSheet(worker: worker),
      isScrollControlled: true,
      backgroundColor: Get.theme.colorScheme.surface.withValues(alpha: 0),
    ).then((_) => fetchWorkers());
  }

  Future<void> deleteWorker(WorkerModel worker) async {
    await _storage.workersBox.delete(worker.id);
    fetchWorkers();
    AppNotifier.success(S.workerDeleted.tr, worker.name);
  }
}
