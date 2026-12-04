// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'flat_level_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FlatLevelModelAdapter extends TypeAdapter<FlatLevelModel> {
  @override
  final int typeId = 10;

  @override
  FlatLevelModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FlatLevelModel(
      id: fields[0] as int?,
      name: fields[1] as String?,
      flats: (fields[2] as List?)?.cast<Flats>(),
    );
  }

  @override
  void write(BinaryWriter writer, FlatLevelModel obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.flats);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlatLevelModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class FlatsAdapter extends TypeAdapter<Flats> {
  @override
  final int typeId = 11;

  @override
  Flats read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Flats(
      id: fields[0] as int?,
      number: fields[1] as String?,
      flattype: fields[2] as Flattype?,
    );
  }

  @override
  void write(BinaryWriter writer, Flats obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.number)
      ..writeByte(2)
      ..write(obj.flattype);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlatsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class FlattypeAdapter extends TypeAdapter<Flattype> {
  @override
  final int typeId = 12;

  @override
  Flattype read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Flattype(
      id: fields[0] as int?,
      typeName: fields[1] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Flattype obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.typeName);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlattypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
