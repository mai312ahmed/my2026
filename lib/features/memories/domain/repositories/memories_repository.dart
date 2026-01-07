import 'package:dartz/dartz.dart';
import '../entities/memory.dart';

abstract class MemoriesRepository {
  Future<Either<Exception, List<Memory>>> getMemories();
  Future<Either<Exception, void>> addMemory(Memory memory);
  Future<Either<Exception, void>> deleteMemory(String id);
}
