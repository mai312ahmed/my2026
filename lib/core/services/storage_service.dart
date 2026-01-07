import 'package:hive_flutter/hive_flutter.dart';
import '../../features/vision_board/data/models/vision_item_model.dart';
import '../../features/goals/data/models/goal_model.dart';
import '../../features/goals/data/models/category_model.dart';
import '../../features/planner/data/models/task_model.dart';
import '../../features/memories/data/models/memory_model.dart';
import '../../features/planner/data/models/day_summary_model.dart';

class StorageService {
  late Box<VisionItemModel> visionBox;

  late Box<CategoryModel> categoryBox;
  late Box<TaskModel> taskBox;
  late Box<MemoryModel> memoriesBox;
  late Box<DaySummaryModel> daySummaryBox;

  Future<void> init() async {
    // Register Adapters
    Hive.registerAdapter(VisionItemModelAdapter());
    Hive.registerAdapter(GoalModelAdapter());
    Hive.registerAdapter(CategoryModelAdapter());
    Hive.registerAdapter(TaskModelAdapter());
    Hive.registerAdapter(MemoryModelAdapter());
    Hive.registerAdapter(DaySummaryModelAdapter());

    // Open Boxes
    visionBox = await Hive.openBox<VisionItemModel>('vision_board');
    visionBox = await Hive.openBox<VisionItemModel>('vision_board');
    // achievementsBox removed
    categoryBox = await Hive.openBox<CategoryModel>('categories_v3');
    taskBox = await Hive.openBox<TaskModel>('tasks');
    memoriesBox = await Hive.openBox<MemoryModel>('memories');
    daySummaryBox = await Hive.openBox<DaySummaryModel>('day_summaries');
  }
}
