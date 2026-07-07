// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'measurement_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MeasurementModelAdapter extends TypeAdapter<MeasurementModel> {
  @override
  final int typeId = 2;

  @override
  MeasurementModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MeasurementModel()
      ..id = fields[0] as String
      ..customerId = fields[1] as String
      ..length = fields[2] as double
      ..chest = fields[3] as double
      ..waist = fields[4] as double
      ..shoulder = fields[5] as double
      ..sleeves = fields[6] as double
      ..collar = fields[7] as double
      ..gheera = fields[8] as double
      ..shalwarLength = fields[9] as double
      ..shalwarMori = fields[10] as double
      ..fabricImagePath = fields[11] as String?
      ..designImagePath = fields[12] as String?
      ..lastUpdated = fields[13] as DateTime?
      ..isSynced = fields[14] as bool
      ..customFields = (fields[15] as Map?)?.cast<String, String>() ?? {};
  }

  @override
  void write(BinaryWriter writer, MeasurementModel obj) {
    writer
      ..writeByte(16)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.customerId)
      ..writeByte(2)
      ..write(obj.length)
      ..writeByte(3)
      ..write(obj.chest)
      ..writeByte(4)
      ..write(obj.waist)
      ..writeByte(5)
      ..write(obj.shoulder)
      ..writeByte(6)
      ..write(obj.sleeves)
      ..writeByte(7)
      ..write(obj.collar)
      ..writeByte(8)
      ..write(obj.gheera)
      ..writeByte(9)
      ..write(obj.shalwarLength)
      ..writeByte(10)
      ..write(obj.shalwarMori)
      ..writeByte(11)
      ..write(obj.fabricImagePath)
      ..writeByte(12)
      ..write(obj.designImagePath)
      ..writeByte(13)
      ..write(obj.lastUpdated)
      ..writeByte(14)
      ..write(obj.isSynced)
      ..writeByte(15)
      ..write(obj.customFields);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MeasurementModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
