import 'package:dartz/dartz.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/goal_repository.dart';
import '../models/category_model.dart';
import '../models/goal_model.dart';

class GoalRepositoryImpl implements GoalRepository {
  final Box<CategoryModel> categoryBox;

  GoalRepositoryImpl(this.categoryBox);

  @override
  Future<Either<Exception, List<Category>>> getCategories() async {
    try {
      final defaultCategories = [
        CategoryModel(
          id: const Uuid().v4(),
          name: "Personal",
          iconCode: "personal",
          goals: <GoalModel>[],
        ),
        CategoryModel(
          id: const Uuid().v4(),
          name: "Career",
          iconCode: "career",
          goals: <GoalModel>[],
        ),
        CategoryModel(
          id: const Uuid().v4(),
          name: "Health",
          iconCode: "health",
          goals: <GoalModel>[],
        ),
        CategoryModel(
          id: const Uuid().v4(),
          name: "Financial",
          iconCode: "financial",
          goals: <GoalModel>[],
        ),
        CategoryModel(
          id: const Uuid().v4(),
          name: "Learning",
          iconCode: "learning",
          goals: <GoalModel>[],
        ),
        CategoryModel(
          id: const Uuid().v4(),
          name: "Spiritual",
          iconCode: "spiritual",
          goals: <GoalModel>[],
        ),
        CategoryModel(
          id: const Uuid().v4(),
          name: "Relationships",
          iconCode: "relationships",
          goals: <GoalModel>[],
        ),
      ];

      // Check for missing defaults and add them
      for (var defaultCat in defaultCategories) {
        final exists = categoryBox.values.any((c) => c.name == defaultCat.name);
        if (!exists) {
          await categoryBox.put(defaultCat.id, defaultCat);
        }
      }

      final items = categoryBox.values.map((e) => e.toEntity()).toList();
      return Right(items);
    } catch (e) {
      return Left(Exception(e.toString()));
    }
  }

  @override
  Future<Either<Exception, void>> addCategory(Category category) async {
    try {
      final model = CategoryModel.fromEntity(category);
      await categoryBox.put(model.id, model);
      return const Right(null);
    } catch (e) {
      return Left(Exception(e.toString()));
    }
  }

  @override
  Future<Either<Exception, void>> updateCategory(Category category) async {
    try {
      final model = CategoryModel.fromEntity(category);
      await categoryBox.put(model.id, model);
      return const Right(null);
    } catch (e) {
      return Left(Exception(e.toString()));
    }
  }

  @override
  Future<Either<Exception, void>> deleteCategory(String id) async {
    try {
      await categoryBox.delete(id);
      return const Right(null);
    } catch (e) {
      return Left(Exception(e.toString()));
    }
  }
}
