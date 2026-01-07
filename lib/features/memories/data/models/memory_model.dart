import 'package:hive/hive.dart';
import '../../domain/entities/memory.dart';

part 'memory_model.g.dart';

@HiveType(typeId: 4) // Type ID 4 for Memory
class MemoryModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String imagePath;

  @HiveField(2)
  final String caption;

  @HiveField(3)
  final DateTime date;

  @HiveField(4, defaultValue: 0)
  final int stickerIndex;

  MemoryModel({
    required this.id,
    required this.imagePath,
    required this.caption,
    required this.date,
    this.stickerIndex = 0,
  });

  factory MemoryModel.fromEntity(Memory memory) {
    return MemoryModel(
      id: memory.id,
      imagePath: memory.imagePath,
      caption: memory.caption,
      date: memory.date,
      stickerIndex: memory.stickerIndex,
    );
  }

  Memory toEntity() {
    return Memory(
      id: id,
      imagePath: imagePath,
      caption: caption,
      date: date,
      stickerIndex: stickerIndex,
    );
  }
}
