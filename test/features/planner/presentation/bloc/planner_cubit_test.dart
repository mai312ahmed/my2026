import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:my2026/features/planner/domain/repositories/planner_repository.dart';
import 'package:my2026/features/planner/presentation/bloc/planner_cubit.dart';
import 'package:my2026/features/planner/presentation/bloc/planner_state.dart';
import 'package:my2026/features/planner/domain/entities/task.dart';
import 'package:my2026/features/planner/domain/entities/day_summary.dart';
import 'package:dartz/dartz.dart' hide Task;

class MockPlannerRepository extends Mock implements PlannerRepository {}

void main() {
  late PlannerCubit plannerCubit;
  late MockPlannerRepository mockPlannerRepository;

  setUp(() {
    mockPlannerRepository = MockPlannerRepository();
    plannerCubit = PlannerCubit(mockPlannerRepository);
    registerFallbackValue(DateTime.now());
    registerFallbackValue(
      Task(
        id: '0',
        title: 'Fallback',
        date: DateTime.now(),
        isCompleted: false,
      ),
    );
  });

  tearDown(() {
    plannerCubit.close();
  });

  group('PlannerCubit', () {
    final tDate = DateTime.now();
    final tTask = Task(
      id: '1',
      title: 'Test Task',
      date: tDate,
      isCompleted: false,
    );
    final tTasks = [tTask];
    final tDaySummary = DaySummary(date: tDate, isDayEnough: false);

    test('initial state is PlannerInitial', () {
      expect(plannerCubit.state, PlannerInitial());
    });

    blocTest<PlannerCubit, PlannerState>(
      'emits [PlannerLoading, PlannerLoaded] when loadTasks is called successfully',
      build: () {
        when(
          () => mockPlannerRepository.getTasksForDay(any()),
        ).thenAnswer((_) async => Right(tTasks));
        when(
          () => mockPlannerRepository.getDaySummary(any()),
        ).thenAnswer((_) async => Right(tDaySummary));
        return plannerCubit;
      },
      act: (cubit) => cubit.loadTasksForDay(tDate),
      expect: () => [
        PlannerLoading(),
        PlannerLoaded(
          tasks: tTasks,
          selectedDate: tDate,
          daySummary: tDaySummary,
        ),
      ],
    );

    blocTest<PlannerCubit, PlannerState>(
      'emits [PlannerLoaded] with updated tasks when addTask is called',
      build: () {
        when(
          () => mockPlannerRepository.addTask(any()),
        ).thenAnswer((_) async => const Right(null));
        when(
          () => mockPlannerRepository.getTasksForDay(any()),
        ).thenAnswer((_) async => Right([tTask]));
        when(
          () => mockPlannerRepository.getDaySummary(any()),
        ).thenAnswer((_) async => Right(tDaySummary));
        return plannerCubit;
      },
      seed: () => PlannerLoaded(
        tasks: [],
        selectedDate: tDate,
        daySummary: tDaySummary,
      ),
      act: (cubit) => cubit.addTask(tTask),
      expect: () => [
        PlannerLoading(),
        PlannerLoaded(
          tasks: [tTask],
          selectedDate: tDate,
          daySummary: tDaySummary,
        ),
      ],
    );
  });
}
