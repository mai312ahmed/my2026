import 'package:equatable/equatable.dart';

class VisionItem extends Equatable {
  final String id;
  final String imagePath;
  final double x;
  final double y;
  final double aspectRatio;
  final double scale;
  final double rotation;
  final int zIndex;

  const VisionItem({
    required this.id,
    required this.imagePath,
    required this.x,
    required this.y,
    this.zIndex = 0,
    this.scale = 1.0,
    this.rotation = 0.0,
    this.aspectRatio = 1.0,
  });

  VisionItem copyWith({
    String? id,
    String? imagePath,
    double? x,
    double? y,
    double? scale,
    double? rotation,
    double? aspectRatio,
    int? zIndex,
  }) {
    return VisionItem(
      id: id ?? this.id,
      imagePath: imagePath ?? this.imagePath,
      x: x ?? this.x,
      y: y ?? this.y,
      scale: scale ?? this.scale,
      rotation: rotation ?? this.rotation,
      aspectRatio: aspectRatio ?? this.aspectRatio,
      zIndex: zIndex ?? this.zIndex,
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
