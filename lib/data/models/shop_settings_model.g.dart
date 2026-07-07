// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shop_settings_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ShopSettingsModelAdapter extends TypeAdapter<ShopSettingsModel> {
  @override
  final int typeId = 4;

  @override
  ShopSettingsModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ShopSettingsModel()
      ..id = fields[0] as String
      ..shopName = fields[1] as String
      ..defaultKameezPrice = fields[2] as double
      ..defaultPantShirtPrice = fields[3] as double
      ..defaultSherwaniPrice = fields[4] as double
      ..defaultCoatSuitPrice = fields[5] as double
      ..bookingTemplate = fields[6] as String? ?? ''
      ..readyTemplate = fields[7] as String? ?? ''
      ..overdueTemplate = fields[8] as String? ?? ''
      ..paymentTemplate = fields[9] as String? ?? ''
      ..deliveryTemplate = fields[10] as String? ?? '';
  }

  @override
  void write(BinaryWriter writer, ShopSettingsModel obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.shopName)
      ..writeByte(2)
      ..write(obj.defaultKameezPrice)
      ..writeByte(3)
      ..write(obj.defaultPantShirtPrice)
      ..writeByte(4)
      ..write(obj.defaultSherwaniPrice)
      ..writeByte(5)
      ..write(obj.defaultCoatSuitPrice)
      ..writeByte(6)
      ..write(obj.bookingTemplate)
      ..writeByte(7)
      ..write(obj.readyTemplate)
      ..writeByte(8)
      ..write(obj.overdueTemplate)
      ..writeByte(9)
      ..write(obj.paymentTemplate)
      ..writeByte(10)
      ..write(obj.deliveryTemplate);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ShopSettingsModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
