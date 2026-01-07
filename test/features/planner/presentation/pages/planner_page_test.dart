import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:my2026/core/theme/app_theme.dart';
import 'package:my2026/core/ui/widgets/scrapbook_loader.dart';
import 'package:my2026/features/planner/presentation/bloc/planner_cubit.dart';
import 'package:my2026/features/planner/presentation/bloc/planner_state.dart';
import 'package:my2026/features/planner/presentation/pages/planner_page.dart';
import 'package:my2026/features/planner/domain/entities/task.dart';
import 'package:my2026/features/planner/domain/entities/day_summary.dart';

class MockPlannerCubit extends MockCubit<PlannerState>
    implements PlannerCubit {}

void main() {
  late MockPlannerCubit mockPlannerCubit;

  setUp(() {
    mockPlannerCubit = MockPlannerCubit();
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      home: BlocProvider<PlannerCubit>.value(
        value: mockPlannerCubit,
        child: const PlannerView(),
      ),
    );
  }

  testWidgets('PlannerPage renders correctly when loaded', (
    WidgetTester tester,
  ) async {
    final tDate = DateTime.now();
    final tTask = Task(
      id: '1',
      title: 'Test Task',
      date: tDate,
      isCompleted: false,
    );
    final tSummary = DaySummary(date: tDate);

    when(() => mockPlannerCubit.state).thenReturn(
      PlannerLoaded(tasks: [tTask], selectedDate: tDate, daySummary: tSummary),
    );

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle(); // Allow builds to settle

    // Verify AppBar/Header (Displays Month Year)

    // Verify Task List Item
    expect(find.text('Test Task'), findsOneWidget);

    // Verify FAB
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('PlannerPage shows loading indicator when loading', (
    WidgetTester tester,
  ) async {
    when(() => mockPlannerCubit.state).thenReturn(PlannerLoading());

    await tester.pumpWidget(createWidgetUnderTest());

    // Check for ScrapbookLoader
    expect(find.byType(ScrapbookLoader), findsOneWidget);
  });
}
