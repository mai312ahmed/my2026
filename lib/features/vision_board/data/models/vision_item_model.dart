import 'package:hive/hive.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/vision_item.dart';

part 'vision_item_model.g.dart';

@HiveType(typeId: 0)
class VisionItemModel extends Equatable {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String imagePath;
  @HiveField(2)
  final double x;
  @HiveField(3)
  final double y;
  @HiveField(4)
  final double scale;
  @HiveField(5)
  final double rotation;
  @HiveField(6)
  final double aspectRatio;
  @HiveField(7)
  final int zIndex;

  const VisionItemModel({
    required this.id,
    required this.imagePath,
    required this.x,
    required this.y,
    this.zIndex = 0,
    this.scale = 1.0,
    this.rotation = 0.0,
    this.aspectRatio = 1.0,
  });

  factory VisionItemModel.fromEntity(VisionItem item) {
    return VisionItemModel(
      id: item.id,
      imagePath: item.imagePath,
      x: item.x,
      y: item.y,
      scale: item.scale,
      rotation: item.rotation,
      aspectRatio: item.aspectRatio,
      zIndex: item.zIndex,
    );
  }

  VisionItem toEntity() {
    return VisionItem(
      id: id,
      imagePath: imagePath,
      x: x,
      y: y,
      scale: scale,
      rotation: rotation,
      aspectRatio: aspectRatio,
      zIndex: zIndex,
    );
  }

  @override
  List<Object> get props => [
    id,
    imagePath,
    x,
    y,
    scale,
    rotation,
    aspectRatio,
    zIndex,
  ];
}
