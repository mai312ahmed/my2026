import 'package:equatable/equatable.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/day_summary.dart';

abstract class PlannerState extends Equatable {
  const PlannerState();
  @override
  List<Object?> get props => [];
}

class PlannerInitial extends PlannerState {}

class PlannerLoading extends PlannerState {}

class PlannerLoaded extends PlannerState {
  final List<Task> tasks;
  final DateTime selectedDate;
  final DaySummary? daySummary;

  const PlannerLoaded({
    required this.tasks,
    required this.selectedDate,
    this.daySummary,
  });

  @override
  List<Object?> get props => [tasks, selectedDate, daySummary];
}

class PlannerError extends PlannerState {
  final String message;
  const PlannerError(this.message);
  @override
  List<Object> get props => [message];
}
