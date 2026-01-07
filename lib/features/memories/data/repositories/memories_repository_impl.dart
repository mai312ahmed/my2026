import 'package:dartz/dartz.dart';
import 'package:hive/hive.dart';
import '../../domain/entities/memory.dart';
import '../../domain/repositories/memories_repository.dart';
import '../models/memory_model.dart';

class MemoriesRepositoryImpl implements MemoriesRepository {
  final Box<MemoryModel> memoryBox;

  MemoriesRepositoryImpl(this.memoryBox);

  @override
  Future<Either<Exception, List<Memory>>> getMemories() async {
    try {
      final memories = memoryBox.values.map((m) => m.toEntity()).toList();
      // Sort by date descending (newest first)
      memories.sort((a, b) => b.date.compareTo(a.date));
      return Right(memories);
    } catch (e) {
      return Left(Exception(e.toString()));
    }
  }

  @override
  Future<Either<Exception, void>> addMemory(Memory memory) async {
    try {
      final model = MemoryModel.fromEntity(memory);
      await memoryBox.put(model.id, model);
      return const Right(null);
    } catch (e) {
      return Left(Exception(e.toString()));
    }
  }

  @override
  Future<Either<Exception, void>> deleteMemory(String id) async {
    try {
      await memoryBox.delete(id);
      return const Right(null);
    } catch (e) {
      return Left(Exception(e.toString()));
    }
  }
}
