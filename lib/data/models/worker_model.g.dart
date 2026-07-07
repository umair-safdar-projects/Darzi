// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'worker_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class WorkerModelAdapter extends TypeAdapter<WorkerModel> {
  @override
  final int typeId = 3;

  @override
  WorkerModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WorkerModel()
      ..id = fields[0] as String
      ..name = fields[1] as String
      ..assignedOrderIds = (fields[2] as List).cast<String>()
      ..completedTasksToday = fields[3] as int
      ..isSynced = fields[4] as bool
      ..phone = fields[5] as String? ?? '';
  }

  @override
  void write(BinaryWriter writer, WorkerModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.assignedOrderIds)
      ..writeByte(3)
      ..write(obj.completedTasksToday)
      ..writeByte(4)
      ..write(obj.isSynced)
      ..writeByte(5)
      ..write(obj.phone);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkerModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
