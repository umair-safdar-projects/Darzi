// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class OrderModelAdapter extends TypeAdapter<OrderModel> {
  @override
  final int typeId = 1;

  @override
  OrderModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return OrderModel()
      ..id = fields[0] as String
      ..orderNumber = fields[1] as String
      ..customerId = fields[2] as String
      ..status = fields[4] as String
      ..isSynced = fields[5] as bool
      ..bookingDate = fields[6] as DateTime
      ..totalAmount = fields[7] as double
      ..advancePaid = fields[8] as double
      ..suitType = fields[9] as String?
      ..deliveryDate = fields[10] as DateTime?
      ..instructions = fields[11] as String?
      ..photoPaths = (fields[12] as List?)?.cast<String>()
      ..shirtStyle = fields[13] as String?
      ..waistcoatToggle = fields[14] as bool? ?? false
      ..pocketDetail = fields[15] as String?
      ..buttonCount = fields[16] as int?
      ..cuffDesign = fields[17] as String?
      ..pocketDesign = fields[18] as String?;
  }

  @override
  void write(BinaryWriter writer, OrderModel obj) {
    writer
      ..writeByte(18)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.orderNumber)
      ..writeByte(2)
      ..write(obj.customerId)
      ..writeByte(4)
      ..write(obj.status)
      ..writeByte(5)
      ..write(obj.isSynced)
      ..writeByte(6)
      ..write(obj.bookingDate)
      ..writeByte(7)
      ..write(obj.totalAmount)
      ..writeByte(8)
      ..write(obj.advancePaid)
      ..writeByte(9)
      ..write(obj.suitType)
      ..writeByte(10)
      ..write(obj.deliveryDate)
      ..writeByte(11)
      ..write(obj.instructions)
      ..writeByte(12)
      ..write(obj.photoPaths)
      ..writeByte(13)
      ..write(obj.shirtStyle)
      ..writeByte(14)
      ..write(obj.waistcoatToggle)
      ..writeByte(15)
      ..write(obj.pocketDetail)
      ..writeByte(16)
      ..write(obj.buttonCount)
      ..writeByte(17)
      ..write(obj.cuffDesign)
      ..writeByte(18)
      ..write(obj.pocketDesign);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrderModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
