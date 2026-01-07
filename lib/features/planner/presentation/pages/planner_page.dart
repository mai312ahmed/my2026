import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/ui/app_drawer.dart';
import '../../../../core/ui/widgets/scale_button.dart';
import '../../../../core/ui/widgets/scrapbook_loader.dart';
import '../../../../injection_container.dart';
import 'package:my2026/features/vision_board/presentation/pages/vision_board_page.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/planner_cubit.dart';
import '../bloc/planner_state.dart';
import '../widgets/week_strip.dart';
import '../widgets/planner_task_list.dart';
import '../widgets/add_task_dialog.dart';

class PlannerPage extends StatelessWidget {
  const PlannerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PlannerCubit>()
        ..migratePastTasks()
        ..loadTasksForDay(DateTime.now()),
      child: const PlannerView(),
    );
  }
}

class PlannerView extends StatefulWidget {
  const PlannerView({super.key});

  @override
  State<PlannerView> createState() => _PlannerViewState();
}

class _PlannerViewState extends State<PlannerView> {
  late ConfettiController _confettiController;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 2),
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  bool _isDateInPast(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final inputDate = DateTime(date.year, date.month, date.day);
    return inputDate.isBefore(today);
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final inputDate = DateTime(date.year, date.month, date.day);
    return inputDate.isAtSameMomentAs(today);
  }

  void _onDateSelected(DateTime date) {
    setState(() => _selectedDate = date);
    context.read<PlannerCubit>().loadTasksForDay(date);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const VisionBoardPage()),
        );
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        drawer: const AppDrawer(),
        // AppBar removed as per user request
        body: Stack(
          children: [
            // Background
            Positioned.fill(
              child: Image.asset(
                'assets/images/paper_bg.png',
                fit: BoxFit.cover,
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  WeekStrip(
                    selectedDate: _selectedDate,
                    onDateSelected: _onDateSelected,
                  ),
                  Expanded(
                    child: BlocListener<PlannerCubit, PlannerState>(
                      listener: (context, state) {
                        // Auto-trigger confetti when day becomes "enough"
                        if (state is PlannerLoaded &&
                            _isToday(_selectedDate) &&
                            (state.daySummary?.isDayEnough ?? false)) {
                          // Check if all priority tasks are completed
                          final totalPriority = state.tasks
                              .where((t) => t.isPriority)
                              .length;
                          final completedPriority = state.tasks
                              .where((t) => t.isPriority && t.isCompleted)
                              .length;

                          if (totalPriority > 0 &&
                              completedPriority == totalPriority) {
                            _confettiController.play();
                          }
                        }
                      },
                      child: BlocBuilder<PlannerCubit, PlannerState>(
                        builder: (context, state) {
                          if (state is PlannerLoading) {
                            return const Center(child: ScrapbookLoader());
                          } else if (state is PlannerLoaded) {
                            return SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Text(
                                      "Tasks",
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black87,
                                          ),
                                    ),
                                  ),
                                  PlannerTaskList(
                                    selectedDate: _selectedDate,
                                    state: state,
                                  ),
                                  // "Mark as Enough" button for today (only if tasks exist)
                                  if (_isToday(_selectedDate) &&
                                      state.tasks.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: ScaleButton(
                                        onPressed: () {
                                          final isEnough =
                                              state.daySummary?.isDayEnough ??
                                              false;
                                          context
                                              .read<PlannerCubit>()
                                              .markDayEnough(
                                                _selectedDate,
                                                !isEnough,
                                              );
                                          if (!isEnough) {
                                            _confettiController.play();
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  "You are enough! Great job today. 🎉",
                                                ),
                                              ),
                                            );
                                          }
                                        },
                                        child: Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 16,
                                          ),
                                          decoration: BoxDecoration(
                                            color:
                                                (state
                                                        .daySummary
                                                        ?.isDayEnough ??
                                                    false)
                                                ? AppTheme.primaryColor
                                                : Colors.white,
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            border: Border.all(
                                              color: AppTheme.primaryColor,
                                              width: 2,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                (state
                                                            .daySummary
                                                            ?.isDayEnough ??
                                                        false)
                                                    ? Icons.check_circle
                                                    : Icons
                                                          .check_circle_outline,
                                                color:
                                                    (state
                                                            .daySummary
                                                            ?.isDayEnough ??
                                                        false)
                                                    ? Colors.white
                                                    : AppTheme.primaryColor,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                (state
                                                            .daySummary
                                                            ?.isDayEnough ??
                                                        false)
                                                    ? "Today was enough ✨"
                                                    : "Mark as Enough",
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleMedium
                                                    ?.copyWith(
                                                      color:
                                                          (state
                                                                  .daySummary
                                                                  ?.isDayEnough ??
                                                              false)
                                                          ? Colors.white
                                                          : AppTheme
                                                                .primaryColor,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  const SizedBox(height: 80), // Padding for fab
                                ],
                              ),
                            );
                          } else if (state is PlannerError) {
                            return Center(child: Text(state.message));
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Confetti Layer
            Align(
              alignment: Alignment.center,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                numberOfParticles: 100, // Doubled from default 50
                emissionFrequency: 0.02, // More particles per second
                colors: const [
                  AppTheme.primaryColor,
                  AppTheme.secondaryColor,
                  Colors.grey,
                  Colors.blueGrey,
                  Colors.amber,
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: _isDateInPast(_selectedDate)
            ? null
            : FloatingActionButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (_) => BlocProvider.value(
                      value: context.read<PlannerCubit>(),
                      child: AddTaskDialog(selectedDate: _selectedDate),
                    ),
                  );
                },
                child: const Icon(Icons.add),
              ),
      ),
    );
  }
}
