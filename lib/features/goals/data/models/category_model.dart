import 'package:hive/hive.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/category.dart';
import 'goal_model.dart';

part 'category_model.g.dart';

@HiveType(typeId: 2) // Unique ID for Category
class CategoryModel extends Equatable {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String iconCode;
  @HiveField(3)
  final List<GoalModel> goals;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.iconCode,
    required this.goals,
  });

  factory CategoryModel.fromEntity(Category category) {
    return CategoryModel(
      id: category.id,
      name: category.name,
      iconCode: category.iconCode,
      goals: category.goals.map((g) => GoalModel.fromEntity(g)).toList(),
    );
  }

  Category toEntity() {
    return Category(
      id: id,
      name: name,
      iconCode: iconCode,
      goals: goals.map((g) => g.toEntity()).toList(),
    );
  }

  @override
  List<Object> get props => [id, name, iconCode, goals];
}
