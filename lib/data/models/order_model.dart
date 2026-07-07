import 'package:hive/hive.dart';

part 'order_model.g.dart';

@HiveType(typeId: 1)
class OrderModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String orderNumber;

  @HiveField(2)
  late String customerId;
  
  @HiveField(4)
  late String status; // 'pending', 'cutting', 'sewing', 'ready', 'delivered', 'overdue'

  @HiveField(5)
  bool isSynced = false;

  @HiveField(6)
  late DateTime bookingDate;

  @HiveField(7)
  late double totalAmount;

  @HiveField(8)
  late double advancePaid;

  @HiveField(9)
  String? suitType; // e.g. 'Shalwar Kameez', 'Coat Suit', 'Sherwani'

  @HiveField(10)
  DateTime? deliveryDate;

  @HiveField(11)
  String? instructions;

  @HiveField(12)
  List<String>? photoPaths;

  // Calculated: totalAmount - advancePaid
  double get balanceDue => totalAmount - advancePaid;
}
