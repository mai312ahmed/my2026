import 'package:equatable/equatable.dart';
import '../enums/task_repetition.dart';

class Task extends Equatable {
  final String id;
  final String title;
  final bool isCompleted;
  final DateTime date;
  final String? linkedGoalId;
  final String? linkedGoalTitle;
  final bool isPriority;
  final TaskRepetition repetition;

  const Task({
    required this.id,
    required this.title,
    required this.isCompleted,
    required this.date,
    this.linkedGoalId,
    this.linkedGoalTitle,
    this.isPriority = false,
    this.repetition = TaskRepetition.none,
  });

  Task copyWith({
    String? id,
    String? title,
    bool? isCompleted,
    DateTime? date,
    String? linkedGoalId,
    String? linkedGoalTitle,
    bool? isPriority,
    TaskRepetition? repetition,
  }) {
    return Task(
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

  @override
  List<Object?> get props => [
    id,
    title,
    isCompleted,
    date,
    linkedGoalId,
    linkedGoalTitle,
    isPriority,
    repetition,
  ];
}
