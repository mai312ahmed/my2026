import 'package:get_it/get_it.dart';
import 'dart:developer';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:my2026/core/services/storage_service.dart';
import 'package:my2026/core/services/notification_service.dart';
import 'package:my2026/features/goals/data/repositories/goal_repository_impl.dart';
import 'package:my2026/features/goals/domain/repositories/goal_repository.dart';
import 'package:my2026/features/goals/presentation/bloc/goals_cubit.dart';
import 'package:my2026/features/planner/data/repositories/planner_repository_impl.dart';
import 'package:my2026/features/planner/domain/repositories/planner_repository.dart';

import 'package:my2026/features/vision_board/data/repositories/vision_board_repository_impl.dart';
import 'package:my2026/features/vision_board/domain/repositories/vision_board_repository.dart';
import 'package:my2026/features/vision_board/presentation/bloc/vision_board_cubit.dart';
import 'package:my2026/features/memories/data/repositories/memories_repository_impl.dart';
import 'package:my2026/features/memories/domain/repositories/memories_repository.dart';
import 'package:my2026/features/memories/presentation/bloc/memories_cubit.dart';
import 'package:my2026/features/planner/presentation/bloc/planner_cubit.dart';

final sl = GetIt.instance; // Service Locator

Future<void> init() async {
  // Hive Init
  await Hive.initFlutter();

  // -- Services --
  final storageService = StorageService();
  await storageService.init();
  sl.registerLazySingleton(() => storageService);

  final notificationService = NotificationService();
  try {
    await notificationService.init();
    await notificationService.requestPermissions();
    await notificationService.requestPermissions();
  } catch (e) {
    log("Failed to initialize notifications: $e");
  }
  sl.registerLazySingleton(() => notificationService);

  // -- Features --

  // Vision Board
  sl.registerLazySingleton<VisionBoardRepository>(
    () => VisionBoardRepositoryImpl(storageService.visionBox),
  );
  sl.registerFactory(() => VisionBoardCubit(sl()));

  // Goals
  sl.registerLazySingleton<GoalRepository>(
    () => GoalRepositoryImpl(storageService.categoryBox),
  );
  sl.registerFactory(() => GoalsCubit(sl()));

  // Planner
  sl.registerLazySingleton<PlannerRepository>(
    () => PlannerRepositoryImpl(
      storageService.taskBox,
      storageService.daySummaryBox,
    ),
  );
  sl.registerFactory(() => PlannerCubit(sl()));

  // Memories
  sl.registerLazySingleton<MemoriesRepository>(
    () => MemoriesRepositoryImpl(storageService.memoriesBox),
  );
  sl.registerFactory(() => MemoriesCubit(sl()));
}
