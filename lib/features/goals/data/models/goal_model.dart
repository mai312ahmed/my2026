import 'package:hive/hive.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/goal.dart';

part 'goal_model.g.dart';

@HiveType(typeId: 5) // Keeping 5 as established.
class GoalModel extends Equatable {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String title;

  // Map 'statusLevel' to Hive field.
  // Previous fields 2 (target) and 3 (current) are gone.
  // We can reuse IDs or use new ones. Better to use new ones to avoid confusion if we didn't wipe data (but we did wipe data).
  // Let's use 5 and 6 for new fields to be safe or reuse if we are sure.
  // Since we changed box name to 'categories_v3', we are starting fresh. Reuse 2 and 3.

  @HiveField(2)
  final int statusLevel;

  @HiveField(3)
  final int month;

  const GoalModel({
    required this.id,
    required this.title,
    required this.statusLevel,
    required this.month,
  });

  factory GoalModel.fromEntity(Goal goal) {
    return GoalModel(
      id: goal.id,
      title: goal.title,
      statusLevel: goal.statusLevel,
      month: goal.month,
    );
  }

  Goal toEntity() {
    return Goal(id: id, title: title, statusLevel: statusLevel, month: month);
  }

  @override
  List<Object?> get props => [id, title, statusLevel, month];
}
