import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../domain/repositories/planner_repository.dart';
import '../../domain/entities/day_summary.dart';
import '../../domain/entities/task.dart';
import '../../domain/enums/task_repetition.dart';
import 'planner_state.dart';

class PlannerCubit extends Cubit<PlannerState> {
  final PlannerRepository repository;

  PlannerCubit(this.repository) : super(PlannerInitial());

  @override
  void emit(PlannerState state) {
    if (!isClosed) {
      super.emit(state);
    }
  }

  Future<void> loadTasksForDay(DateTime date) async {
    emit(PlannerLoading());
    final tasksResult = await repository.getTasksForDay(date);
    final summaryResult = await repository.getDaySummary(date);

    tasksResult.fold((failure) => emit(PlannerError(failure.toString())), (
      tasks,
    ) async {
      final summary = summaryResult.getOrElse(() => null);
      emit(
        PlannerLoaded(tasks: tasks, selectedDate: date, daySummary: summary),
      );
    });
  }

  Future<void> addTask(Task task) async {
    if (state is PlannerLoaded) {
      final currentState = state as PlannerLoaded;
      final result = await repository.addTask(task);
      result.fold(
        (failure) => emit(PlannerError(failure.toString())),
        (_) => loadTasksForDay(currentState.selectedDate),
      );
    }
  }

  Future<void> updateTask(Task task) async {
    if (state is PlannerLoaded) {
      final currentState = state as PlannerLoaded;
      final result = await repository.updateTask(task);
      result.fold(
        (failure) => emit(PlannerError(failure.toString())),
        (_) => loadTasksForDay(currentState.selectedDate),
      );
    }
  }

  Future<void> toggleTaskCompletion(Task task) async {
    if (state is PlannerLoaded) {
      final currentState = state as PlannerLoaded;
      final isNowCompleted = !task.isCompleted;
      final updatedTask = task.copyWith(isCompleted: isNowCompleted);
      final result = await repository.updateTask(updatedTask);
      result.fold((failure) => emit(PlannerError(failure.toString())), (
        _,
      ) async {
        // Recurrence Logic: If Completed & has repetition -> Schedule next task
        if (isNowCompleted && task.repetition != TaskRepetition.none) {
          DateTime nextDate = task.date;
          if (task.repetition == TaskRepetition.daily) {
            nextDate = task.date.add(const Duration(days: 1));
          } else if (task.repetition == TaskRepetition.weekly) {
            nextDate = task.date.add(const Duration(days: 7));
          }

          // Create next task copy
          // We intentionally allow duplicates (multiple daily tasks of same name)
          // or you could check existence first. For simplicity: just add.
          final nextTask = task.copyWith(
            id: const Uuid().v4(), // New ID
            date: nextDate,
            isCompleted: false, // Reset completion
            // repetition stays same, so the next one also recurs
          );
          await repository.addTask(nextTask);
        }

        await loadTasksForDay(currentState.selectedDate);

        // Auto-trigger "day enough" if 3 priority tasks are completed
        await _checkAndAutoCompleteDayEnough();
      });
    }
  }

  Future<void> toggleTaskPriority(Task task) async {
    if (state is PlannerLoaded) {
      final currentState = state as PlannerLoaded;
      final updatedTask = task.copyWith(isPriority: !task.isPriority);
      final result = await repository.updateTask(updatedTask);
      result.fold(
        (failure) => emit(PlannerError(failure.toString())),
        (_) => loadTasksForDay(currentState.selectedDate),
      );
    }
  }

  Future<void> _checkAndAutoCompleteDayEnough() async {
    if (state is PlannerLoaded) {
      final currentState = state as PlannerLoaded;
      final currentSummary = currentState.daySummary;

      // Count total and completed priority tasks
      final totalPriorityTasks = currentState.tasks
          .where((task) => task.isPriority)
          .length;

      final completedPriorityTasks = currentState.tasks
          .where((task) => task.isPriority && task.isCompleted)
          .length;

      // Auto-trigger "day enough" ONLY if:
      // 1. There are priority tasks (count > 0) - IMPORTANT: don't trigger if no priorities!
      // 2. All priority tasks are completed
      // 3. Day not already marked as enough
      if (totalPriorityTasks > 0 &&
          completedPriorityTasks == totalPriorityTasks &&
          (currentSummary == null || !currentSummary.isDayEnough)) {
        final newSummary = DaySummary(
          date: currentState.selectedDate,
          isDayEnough: true,
        );
        await repository.saveDaySummary(newSummary);

        // Reload to update UI
        await loadTasksForDay(currentState.selectedDate);
      }
    }
  }

  Future<void> deleteTask(String taskId) async {
    if (state is PlannerLoaded) {
      final currentState = state as PlannerLoaded;
      final result = await repository.deleteTask(taskId);
      result.fold(
        (failure) => emit(PlannerError(failure.toString())),
        (_) => loadTasksForDay(currentState.selectedDate),
      );
    }
  }

  Future<void> migratePastTasks() async {
    final result = await repository.migrateUncompletedPastTasks(DateTime.now());
    result.fold((failure) => emit(PlannerError(failure.toString())), (_) {
      if (state is PlannerLoaded) {
        loadTasksForDay((state as PlannerLoaded).selectedDate);
      } else {
        loadTasksForDay(DateTime.now());
      }
    });
  }

  Future<void> markDayEnough(DateTime date, bool isEnough) async {
    if (state is PlannerLoaded) {
      final currentState = state as PlannerLoaded;
      final currentSummary = currentState.daySummary ?? DaySummary(date: date);
      final updatedSummary = currentSummary.copyWith(isDayEnough: isEnough);

      emit(
        PlannerLoaded(
          tasks: currentState.tasks,
          selectedDate: currentState.selectedDate,
          daySummary: updatedSummary,
        ),
      );

      await repository.saveDaySummary(updatedSummary);
    }
  }
}
