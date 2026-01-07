import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/ui/app_drawer.dart';
import '../../../../core/ui/widgets/torn_paper_empty_state.dart';
import '../../../../core/ui/widgets/scrapbook_loader.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/category.dart';
import 'package:my2026/features/vision_board/presentation/pages/vision_board_page.dart';
import '../bloc/goals_cubit.dart';
import '../bloc/goals_state.dart';
import '../widgets/goals_header.dart';
import '../widgets/month_selector.dart';
import '../widgets/goal_category_card.dart';

class GoalsPage extends StatelessWidget {
  const GoalsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<GoalsCubit>()..loadGoals(),
      child: const GoalsView(),
    );
  }
}

class GoalsView extends StatefulWidget {
  const GoalsView({super.key});

  @override
  State<GoalsView> createState() => _GoalsViewState();
}

class _GoalsViewState extends State<GoalsView> {
  late int _selectedMonth; // 1-12

  @override
  void initState() {
    super.initState();
    _selectedMonth = DateTime.now().month;
  }

  void _onMonthSelected(int month) {
    setState(() {
      _selectedMonth = month;
    });
  }

  String _getMonthName(int month) {
    const months = [
      "January",
      "February",
      "March",
      "April",
      "May",
      "June",
      "July",
      "August",
      "September",
      "October",
      "November",
      "December",
    ];
    return months[month - 1];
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
        extendBodyBehindAppBar: true,
        drawer: const AppDrawer(),
        body: Stack(
          children: [
            // 1. Background Image
            Positioned.fill(
              child: Image.asset(
                'assets/images/paper_bg.png',
                fit: BoxFit.cover,
              ),
            ),

            // 2. Content
            SafeArea(
              child: BlocBuilder<GoalsCubit, GoalsState>(
                builder: (context, state) {
                  if (state is GoalsLoading) {
                    return const Center(child: ScrapbookLoader());
                  } else if (state is GoalsLoaded) {
                    return _buildContent(context, state.categories);
                  } else if (state is GoalsError) {
                    return Center(child: Text(state.message));
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, List<Category> allCategories) {
    // Filter goals based on selection
    final filteredCategories = <Category>[];
    final currentMonth = DateTime.now().month;
    // Assuming annual cycle for 2026. If selected is less than current real month, it's past.
    final isPastMonth = _selectedMonth < currentMonth;

    int totalGoalsMonth = 0;
    int totalScore = 0; // Sum of status levels (0-4)
    int maxPossibleScore = 0; // totalGoals * 4

    for (var cat in allCategories) {
      final relevantGoals = cat.goals.where((g) {
        return g.month == _selectedMonth;
      }).toList();

      // If past month, only show categories that actually have goals.
      // If current/future, show all so user can add.
      if (isPastMonth && relevantGoals.isEmpty) {
        continue;
      }

      // Always add the category (subject to above filter)
      filteredCategories.add(cat.copyWith(goals: relevantGoals));

      if (relevantGoals.isNotEmpty) {
        totalGoalsMonth += relevantGoals.length;
        for (var g in relevantGoals) {
          int score = g.statusLevel < 0 ? 0 : g.statusLevel;
          totalScore += score;
        }
      }
    }

    maxPossibleScore = totalGoalsMonth * 4;
    double overallProgress = maxPossibleScore == 0
        ? 0
        : totalScore / maxPossibleScore;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.only(
            top: 20.0,
            left: 10.0,
            right: 10.0,
            bottom: 5.0,
          ),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GoalsHeader(
                  totalGoals: totalGoalsMonth,
                  progress: overallProgress,
                  isPastMonth: isPastMonth,
                ),
                const SizedBox(height: 20),
                MonthSelector(
                  selectedMonth: _selectedMonth,
                  onMonthSelected: _onMonthSelected,
                ),
              ],
            ),
          ),
        ),

        if (filteredCategories.isEmpty)
          SliverToBoxAdapter(
            child: TornPaperEmptyState(
              message: isPastMonth
                  ? "Rest is part of the journey.\nReady for the next chapter? 🌿"
                  : "No goals for ${_getMonthName(_selectedMonth)} yet.\nAdd one below!",
              icon: isPastMonth ? Icons.spa_outlined : Icons.flag_outlined,
            ),
          ),

        SliverPadding(
          padding: const EdgeInsets.fromLTRB(10.0, 5.0, 10.0, 10.0),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final cat = filteredCategories[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: GoalCategoryCard(
                  category: cat,
                  allCategories: allCategories,
                  isReadOnly: isPastMonth,
                  allowReaction:
                      !(_selectedMonth >
                          currentMonth), // Disable reaction for future
                  selectedMonth: _selectedMonth,
                ),
              );
            }, childCount: filteredCategories.length),
          ),
        ),
      ],
    );
  }
}
