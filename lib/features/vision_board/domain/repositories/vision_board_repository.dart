import 'package:dartz/dartz.dart';
import '../entities/vision_item.dart';

abstract class VisionBoardRepository {
  Future<Either<Exception, List<VisionItem>>> getVisionItems();
  Future<Either<Exception, void>> addVisionItem(VisionItem item);
  Future<Either<Exception, void>> updateVisionItem(VisionItem item);
  Future<Either<Exception, void>> deleteVisionItem(String id);
}
