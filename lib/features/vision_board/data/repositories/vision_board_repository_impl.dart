import 'package:dartz/dartz.dart';
import 'package:hive/hive.dart';
import '../../domain/entities/vision_item.dart';
import '../../domain/repositories/vision_board_repository.dart';
import '../models/vision_item_model.dart';

class VisionBoardRepositoryImpl implements VisionBoardRepository {
  final Box<VisionItemModel> visionBox;

  VisionBoardRepositoryImpl(this.visionBox);

  @override
  Future<Either<Exception, List<VisionItem>>> getVisionItems() async {
    try {
      final items = visionBox.values.map((e) => e.toEntity()).toList()
        ..sort((a, b) => a.zIndex.compareTo(b.zIndex));
      return Right(items);
    } catch (e) {
      return Left(Exception(e.toString()));
    }
  }

  @override
  Future<Either<Exception, void>> addVisionItem(VisionItem item) async {
    try {
      final model = VisionItemModel.fromEntity(item);
      await visionBox.put(model.id, model);
      return const Right(null);
    } catch (e) {
      return Left(Exception(e.toString()));
    }
  }

  @override
  Future<Either<Exception, void>> updateVisionItem(VisionItem item) async {
    try {
      final model = VisionItemModel.fromEntity(item);
      await visionBox.put(model.id, model);
      return const Right(null);
    } catch (e) {
      return Left(Exception(e.toString()));
    }
  }

  @override
  Future<Either<Exception, void>> deleteVisionItem(String id) async {
    try {
      await visionBox.delete(id);
      return const Right(null);
    } catch (e) {
      return Left(Exception(e.toString()));
    }
  }
}
