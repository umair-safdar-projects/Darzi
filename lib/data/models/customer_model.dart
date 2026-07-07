import 'package:hive/hive.dart';

part 'customer_model.g.dart';

@HiveType(typeId: 0)
class CustomerModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late String phone;

  @HiveField(3)
  bool isSynced = false;

  @HiveField(4)
  DateTime? createdAt;

  @HiveField(5)
  bool isVip = false;

  @HiveField(6)
  String? profileImagePath;
}
