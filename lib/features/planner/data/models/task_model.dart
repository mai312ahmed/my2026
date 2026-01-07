import 'package:hive/hive.dart';
import 'package:equatable/equatable.dart';
import 'package:my2026/features/planner/domain/entities/task.dart';
import '../../domain/enums/task_repetition.dart';

part 'task_model.g.dart';

@HiveType(typeId: 3) // Unique ID for Task
class TaskModel extends Equatable {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String title;
  @HiveField(2)
  final bool isCompleted;
  @HiveField(3)
  final DateTime date;
  @HiveField(4)
  final String? linkedGoalId;
  @HiveField(5)
  final String? linkedGoalTitle;
  @HiveField(6)
  final bool isPriority;
  @HiveField(7)
  final String repetition; // Stored as String name of enum

  const TaskModel({
    required this.id,
    required this.title,
    required this.isCompleted,
    required this.date,
    this.linkedGoalId,
    this.linkedGoalTitle,
    this.isPriority = false,
    this.repetition = 'none',
  });

  TaskModel copyWith({
    String? id,
    String? title,
    bool? isCompleted,
    DateTime? date,
    String? linkedGoalId,
    String? linkedGoalTitle,
    bool? isPriority,
    String? repetition,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      date: date ?? this.date,
      linkedGoalId: linkedGoalId ?? this.linkedGoalId,
      linkedGoalTitle: linkedGoalTitle ?? this.linkedGoalTitle,
      isPriority: isPriority ?? this.isPriority,
      repetition: repetition ?? this.repetition,
    );
  }

  factory TaskModel.fromEntity(Task task) {
    return TaskModel(
      id: task.id,
      title: task.title,
      isCompleted: task.isCompleted,
      date: task.date,
      linkedGoalId: task.linkedGoalId,
      linkedGoalTitle: task.linkedGoalTitle,
      isPriority: task.isPriority,
      repetition: task.repetition.name,
    );
  }

  Task toEntity() {
    return Task(
      id: id,
      title: title,
      isCompleted: isCompleted,
      date: date,
      linkedGoalId: linkedGoalId,
      linkedGoalTitle: linkedGoalTitle,
      isPriority: isPriority,
      repetition: TaskRepetition.values.firstWhere(
        (e) => e.name == repetition,
        orElse: () => TaskRepetition.none,
      ),
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    isCompleted,
    date,
    linkedGoalId,
    linkedGoalTitle,
    isPriority,
  ];
}
