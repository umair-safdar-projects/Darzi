import 'package:hive/hive.dart';

part 'worker_model.g.dart';

@HiveType(typeId: 3)
class WorkerModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  List<String> assignedOrderIds = [];

  @HiveField(3)
  int completedTasksToday = 0;

  @HiveField(4)
  bool isSynced = false;

  @HiveField(5)
  String phone = '';
}
