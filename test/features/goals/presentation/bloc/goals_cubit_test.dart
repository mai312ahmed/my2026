import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:my2026/features/goals/domain/repositories/goal_repository.dart';
import 'package:my2026/features/goals/presentation/bloc/goals_cubit.dart';
import 'package:my2026/features/goals/presentation/bloc/goals_state.dart';
import 'package:my2026/features/goals/domain/entities/category.dart';
import 'package:my2026/features/goals/domain/entities/goal.dart';
import 'package:dartz/dartz.dart';

class MockGoalRepository extends Mock implements GoalRepository {}

void main() {
  late GoalsCubit goalsCubit;
  late MockGoalRepository mockGoalRepository;

  setUp(() {
    mockGoalRepository = MockGoalRepository();
    goalsCubit = GoalsCubit(mockGoalRepository);
    registerFallbackValue(
      Category(
        id: '0',
        name: 'Fallback',
        iconCode: '0',
        goals: [
          Goal(id: '0', title: 'Fallback Goal', statusLevel: 0, month: 1),
        ],
      ),
    );
  });

  tearDown(() {
    goalsCubit.close();
  });

  group('GoalsCubit', () {
    final tGoal = Goal(id: '1', title: 'Test Goal', statusLevel: 0, month: 1);
    final tCategory = Category(
      id: '1',
      name: 'Test Category',
      iconCode: '58848',
      goals: [tGoal],
    );
    final tCategories = [tCategory];

    test('initial state is GoalsInitial', () {
      expect(goalsCubit.state, GoalsInitial());
    });

    blocTest<GoalsCubit, GoalsState>(
      'emits [GoalsLoading, GoalsLoaded] when loadGoals is called successfully',
      build: () {
        when(
          () => mockGoalRepository.getCategories(),
        ).thenAnswer((_) async => Right(tCategories));
        return goalsCubit;
      },
      act: (cubit) => cubit.loadGoals(),
      expect: () => [GoalsLoading(), GoalsLoaded(categories: tCategories)],
    );

    blocTest<GoalsCubit, GoalsState>(
      'emits [GoalsLoaded] when updateCategory is called',
      build: () {
        when(
          () => mockGoalRepository.updateCategory(any()),
        ).thenAnswer((_) async => const Right(null));
        when(
          () => mockGoalRepository.getCategories(),
        ).thenAnswer((_) async => Right(tCategories));
        return goalsCubit;
      },
      seed: () => GoalsLoaded(categories: tCategories),
      act: (cubit) => cubit.updateCategory(tCategory),
      expect: () => [GoalsLoading(), GoalsLoaded(categories: tCategories)],
    );
  });
}
