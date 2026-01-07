// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vision_item_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class VisionItemModelAdapter extends TypeAdapter<VisionItemModel> {
  @override
  final int typeId = 0;

  @override
  VisionItemModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return VisionItemModel(
      id: fields[0] as String,
      imagePath: fields[1] as String,
      x: fields[2] as double,
      y: fields[3] as double,
      zIndex: fields[7] as int,
      scale: fields[4] as double,
      rotation: fields[5] as double,
      aspectRatio: fields[6] as double,
    );
  }

  @override
  void write(BinaryWriter writer, VisionItemModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.imagePath)
      ..writeByte(2)
      ..write(obj.x)
      ..writeByte(3)
      ..write(obj.y)
      ..writeByte(4)
      ..write(obj.scale)
      ..writeByte(5)
      ..write(obj.rotation)
      ..writeByte(6)
      ..write(obj.aspectRatio)
      ..writeByte(7)
      ..write(obj.zIndex);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VisionItemModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
