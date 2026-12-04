// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tower_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TowerModelAdapter extends TypeAdapter<TowerModel> {
  @override
  final int typeId = 0;

  @override
  TowerModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TowerModel(
      id: fields[0] as int?,
      name: fields[1] as String?,
      project: fields[2] as int?,
      zones: (fields[3] as List?)?.cast<Zones>(),
    );
  }

  @override
  void write(BinaryWriter writer, TowerModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.project)
      ..writeByte(3)
      ..write(obj.zones);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TowerModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ZonesAdapter extends TypeAdapter<Zones> {
  @override
  final int typeId = 1;

  @override
  Zones read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Zones(
      id: fields[0] as int?,
      name: fields[1] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Zones obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ZonesAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
