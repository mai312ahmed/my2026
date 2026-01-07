import 'package:dartz/dartz.dart' hide Task;
import '../entities/task.dart';
import '../entities/day_summary.dart';

abstract class PlannerRepository {
  Future<Either<Exception, List<Task>>> getTasksForMonth(DateTime month);
  Future<Either<Exception, List<Task>>> getTasksForDay(DateTime day);
  Future<Either<Exception, void>> addTask(Task task);
  Future<Either<Exception, void>> updateTask(Task task);
  Future<Either<Exception, void>> deleteTask(String id);
  Future<Either<Exception, void>> migrateUncompletedPastTasks(DateTime now);
  Future<Either<Exception, DaySummary?>> getDaySummary(DateTime date);
  Future<Either<Exception, void>> saveDaySummary(DaySummary summary);
}
