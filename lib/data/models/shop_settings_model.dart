import 'package:hive/hive.dart';

part 'shop_settings_model.g.dart';

@HiveType(typeId: 4)
class ShopSettingsModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  String shopName = 'Meri Dukaan';

  @HiveField(2)
  double defaultKameezPrice = 1200.0;

  @HiveField(3)
  double defaultPantShirtPrice = 1500.0;

  @HiveField(4)
  double defaultSherwaniPrice = 3000.0;

  @HiveField(5)
  double defaultCoatSuitPrice = 2500.0;

  @HiveField(6)
  String bookingTemplate = '';

  @HiveField(7)
  String readyTemplate = '';

  @HiveField(8)
  String overdueTemplate = '';

  @HiveField(9)
  String paymentTemplate = '';

  @HiveField(10)
  String deliveryTemplate = '';
}
