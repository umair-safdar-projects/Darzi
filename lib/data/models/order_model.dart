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
  late String status;

  @HiveField(5)
  bool isSynced = false;

  @HiveField(6)
  late DateTime bookingDate;

  @HiveField(7)
  late double totalAmount;

  @HiveField(8)
  late double advancePaid;

  /// Per-order styling — unique for each order on the same customer.
  @HiveField(9)
  String? suitType;

  @HiveField(10)
  DateTime? deliveryDate;

  @HiveField(11)
  String? instructions;

  @HiveField(12)
  List<String>? photoPaths;

  @HiveField(13)
  String? shirtStyle;

  @HiveField(14)
  bool waistcoatToggle = false;

  @HiveField(15)
  String? pocketDetail;

  @HiveField(16)
  int? buttonCount;

  @HiveField(17)
  String? cuffDesign;

  @HiveField(18)
  String? pocketDesign;

  double get balanceDue => totalAmount - advancePaid;

  /// Styling fields formatted for receipts and detail views.
  Map<String, String> get stylingFields {
    final fields = <String, String>{};
    if (suitType?.trim().isNotEmpty == true) fields['Suit Type'] = suitType!.trim();
    if (shirtStyle?.trim().isNotEmpty == true) fields['Shirt Style'] = shirtStyle!.trim();
    if (waistcoatToggle) fields['Waistcoat'] = 'Yes';
    if (pocketDetail?.trim().isNotEmpty == true) fields['Pocket Detail'] = pocketDetail!.trim();
    if (buttonCount != null && buttonCount! > 0) fields['Button Count'] = '$buttonCount';
    if (cuffDesign?.trim().isNotEmpty == true) fields['Cuff Design'] = cuffDesign!.trim();
    if (pocketDesign?.trim().isNotEmpty == true) fields['Pocket Design'] = pocketDesign!.trim();
    return fields;
  }

  Map<String, dynamic> toBackupJson() => {
        'id': id,
        'orderNumber': orderNumber,
        'customerId': customerId,
        'status': status,
        'totalAmount': totalAmount,
        'advancePaid': advancePaid,
        'suitType': suitType,
        'shirtStyle': shirtStyle,
        'waistcoatToggle': waistcoatToggle,
        'pocketDetail': pocketDetail,
        'buttonCount': buttonCount,
        'cuffDesign': cuffDesign,
        'pocketDesign': pocketDesign,
        'bookingDate': bookingDate.toIso8601String(),
        'deliveryDate': deliveryDate?.toIso8601String(),
        'instructions': instructions,
        'photoPaths': photoPaths,
      };

  static OrderModel fromBackupJson(Map<String, dynamic> json) {
    return OrderModel()
      ..id = json['id'] as String
      ..orderNumber = json['orderNumber'] as String
      ..customerId = json['customerId'] as String
      ..status = json['status'] as String
      ..totalAmount = (json['totalAmount'] as num).toDouble()
      ..advancePaid = (json['advancePaid'] as num).toDouble()
      ..suitType = json['suitType'] as String?
      ..shirtStyle = json['shirtStyle'] as String?
      ..waistcoatToggle = json['waistcoatToggle'] as bool? ?? false
      ..pocketDetail = json['pocketDetail'] as String?
      ..buttonCount = (json['buttonCount'] as num?)?.toInt()
      ..cuffDesign = json['cuffDesign'] as String?
      ..pocketDesign = json['pocketDesign'] as String?
      ..bookingDate = json['bookingDate'] != null
          ? DateTime.parse(json['bookingDate'] as String)
          : DateTime.now()
      ..deliveryDate = json['deliveryDate'] != null
          ? DateTime.parse(json['deliveryDate'] as String)
          : null
      ..instructions = json['instructions'] as String?
      ..photoPaths = (json['photoPaths'] as List?)?.cast<String>()
      ..isSynced = false;
  }

  Map<String, dynamic> toFirestoreJson() => {
        'customerId': customerId,
        'status': status,
        'bookingDate': bookingDate.toIso8601String(),
        'totalAmount': totalAmount,
        'advancePaid': advancePaid,
        'suitType': suitType,
        'shirtStyle': shirtStyle,
        'waistcoatToggle': waistcoatToggle,
        'pocketDetail': pocketDetail,
        'buttonCount': buttonCount,
        'cuffDesign': cuffDesign,
        'pocketDesign': pocketDesign,
        'deliveryDate': deliveryDate?.toIso8601String(),
        'instructions': instructions,
      };
}
