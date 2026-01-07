import 'package:dartz/dartz.dart' hide Task;
import 'package:hive/hive.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/planner_repository.dart';
import '../../domain/entities/day_summary.dart';
import '../models/task_model.dart';
import '../models/day_summary_model.dart';

class PlannerRepositoryImpl implements PlannerRepository {
  final Box<TaskModel> taskBox;
  final Box<DaySummaryModel> daySummaryBox;

  PlannerRepositoryImpl(this.taskBox, this.daySummaryBox);

  @override
  Future<Either<Exception, List<Task>>> getTasksForDay(DateTime day) async {
    try {
      final tasks = taskBox.values
          .where((t) => isSameDay(t.date, day))
          .map((e) => e.toEntity())
          .toList();
      return Right(tasks);
    } catch (e) {
      return Left(Exception(e.toString()));
    }
  }

  @override
  Future<Either<Exception, List<Task>>> getTasksForMonth(DateTime month) async {
    try {
      final tasks = taskBox.values
          .where(
            (t) => t.date.year == month.year && t.date.month == month.month,
          )
          .map((e) => e.toEntity())
          .toList();
      return Right(tasks);
    } catch (e) {
      return Left(Exception(e.toString()));
    }
  }

  @override
  Future<Either<Exception, void>> addTask(Task task) async {
    try {
      final model = TaskModel.fromEntity(task);
      await taskBox.put(model.id, model);
      return const Right(null);
    } catch (e) {
      return Left(Exception(e.toString()));
    }
  }

  @override
  Future<Either<Exception, void>> updateTask(Task task) async {
    try {
      final model = TaskModel.fromEntity(task);
      await taskBox.put(model.id, model);
      return const Right(null);
    } catch (e) {
      return Left(Exception(e.toString()));
    }
  }

  @override
  Future<Either<Exception, void>> deleteTask(String id) async {
    try {
      await taskBox.delete(id);
      return const Right(null);
    } catch (e) {
      return Left(Exception(e.toString()));
    }
  }

  @override
  Future<Either<Exception, void>> migrateUncompletedPastTasks(
    DateTime now,
  ) async {
    try {
      final today = DateTime(now.year, now.month, now.day);
      final tasksToMigrate = taskBox.values.where((t) {
        if (t.isCompleted) return false;
        final taskDate = DateTime(t.date.year, t.date.month, t.date.day);
        return taskDate.isBefore(today);
      }).toList();

      for (var taskModel in tasksToMigrate) {
        final updatedModel = taskModel.copyWith(date: today);
        await taskBox.put(updatedModel.id, updatedModel);
      }
      return const Right(null);
    } catch (e) {
      return Left(Exception(e.toString()));
    }
  }

  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Future<Either<Exception, DaySummary?>> getDaySummary(DateTime date) async {
    try {
      final key = _getDayKey(date);
      final summaryModel = daySummaryBox.get(key);
      return Right(summaryModel?.toEntity());
    } catch (e) {
      return Left(Exception(e.toString()));
    }
  }

  @override
  Future<Either<Exception, void>> saveDaySummary(DaySummary summary) async {
    try {
      final key = _getDayKey(summary.date);
      final model = DaySummaryModel.fromEntity(summary);
      await daySummaryBox.put(key, model);
      return const Right(null);
    } catch (e) {
      return Left(Exception(e.toString()));
    }
  }

  String _getDayKey(DateTime date) {
    return '${date.year}-${date.month}-${date.day}';
  }
}
