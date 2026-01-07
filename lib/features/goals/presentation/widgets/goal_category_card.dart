import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my2026/core/theme/app_theme.dart';
import 'package:my2026/core/ui/widgets/torn_paper_card.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/goal.dart';
import '../bloc/goals_cubit.dart';
import 'add_goal_dialog.dart';

class GoalCategoryCard extends StatelessWidget {
  final Category category;
  final List<Category> allCategories;
  final bool isReadOnly;
  final bool allowReaction;
  final int selectedMonth;

  const GoalCategoryCard({
    super.key,
    required this.category,
    required this.allCategories,
    this.isReadOnly = false,
    this.allowReaction = true,
    required this.selectedMonth,
  });

  String _getEmojiForLevel(int level) {
    switch (level) {
      case 0:
        return "\uD83D\uDE1E"; // Disappointed
      case 1:
        return "\uD83D\uDE10"; // Neutral
      case 2:
        return "\uD83D\uDE42"; // Slight Smile
      case 3:
        return "\uD83D\uDE0A"; // Happy
      case 4:
        return "\uD83E\uDD29"; // Star Struck
      default:
        return "";
    }
  }

  String _getStatusLabel(int level) {
    switch (level) {
      case 0:
        return "Not Started";
      case 1:
        return "Started";
      case 2:
        return "Going Well";
      case 3:
        return "Almost Done";
      case 4:
        return "Accomplished!";
      default:
        return "";
    }
  }

  void _updateGoalValue(
    BuildContext context,
    Goal goal,
    int newLevel,
    String catId,
  ) {
    final cat = allCategories.firstWhere((c) => c.id == catId);
    final updatedGoals = cat.goals.map((g) {
      if (g.id == goal.id) {
        return g.copyWith(statusLevel: newLevel);
      }
      return g;
    }).toList();
    context.read<GoalsCubit>().updateCategory(
      cat.copyWith(goals: updatedGoals),
    );
  }

  void _deleteGoal(BuildContext context, Goal goal, String catId) {
    final cat = allCategories.firstWhere((c) => c.id == catId);
    final updatedGoals = cat.goals.where((g) => g.id != goal.id).toList();
    context.read<GoalsCubit>().updateCategory(
      cat.copyWith(goals: updatedGoals),
    );
  }

  void _showStatusPicker(BuildContext context, Goal goal) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFFDFBF7),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "How are you doing on this goal?",
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(5, (index) {
                  return GestureDetector(
                    onTap: () {
                      Navigator.pop(ctx);
                      _updateGoalValue(context, goal, index, category.id);
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _getEmojiForLevel(index),
                          style: const TextStyle(fontSize: 40),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _getStatusLabel(index),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: goal.statusLevel == index
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: goal.statusLevel == index
                                ? AppTheme.primaryColor
                                : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddGoalDialog(BuildContext context, {Goal? goalToEdit}) {
    final goalsCubit = context.read<GoalsCubit>();
    showDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: goalsCubit,
        child: AddGoalDialog(
          allCategories: allCategories,
          goalToEdit: goalToEdit,
          categoryId: category.id,
          selectedMonth: selectedMonth,
        ),
      ),
    );
  }

  Widget _buildGoalItem(BuildContext context, Goal goal) {
    final isUnset = goal.statusLevel == -1;
    final emoji = isUnset ? "" : _getEmojiForLevel(goal.statusLevel);

    Widget content = ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      title: Text(
        goal.title,
        style: const TextStyle(fontSize: 18, color: Colors.black87),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: (isReadOnly || !allowReaction)
                ? null
                : () => _showStatusPicker(context, goal),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: isUnset
                  ? Icon(
                      Icons.add_reaction_outlined,
                      size: 24,
                      color: allowReaction
                          ? Colors.grey
                          : Colors.grey.withValues(alpha: 0.3),
                    )
                  : Text(emoji, style: const TextStyle(fontSize: 24)),
            ),
          ),
        ],
      ),
    );

    if (isReadOnly) {
      return content;
    }

    return Dismissible(
      key: Key(goal.id),
      direction: DismissDirection.horizontal,
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        color: AppTheme.primaryColor.withValues(alpha: 0.2),
        child: const Icon(Icons.edit, color: AppTheme.primaryColor),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.red.withValues(alpha: 0.2),
        child: const Icon(Icons.delete, color: Colors.red),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          // Edit Action (Swipe Right)
          _showAddGoalDialog(context, goalToEdit: goal);
          return false; // Don't dismiss
        } else {
          // Delete Action (Swipe Left)
          return true; // Proceed to dismiss/delete
        }
      },
      onDismissed: (direction) {
        if (direction == DismissDirection.endToStart) {
          _deleteGoal(context, goal, category.id);
        }
      },
      child: content,
    );
  }

  @override
  Widget build(BuildContext context) {
    return TornPaperCard(
      color: Colors.white,
      elevation: 4,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: false,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.secondaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _getCategoryIcon(category.iconCode),
              color: AppTheme.secondaryColor,
            ),
          ),
          title: Text(
            category.name,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          children: [
            ...category.goals.map((goal) => _buildGoalItem(context, goal)),
            if (!isReadOnly)
              ListTile(
                onTap: () => _showAddGoalDialog(context),
                leading: const Icon(Icons.add, color: AppTheme.primaryColor),
                title: Text(
                  "Add New Goal",
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 0,
                ),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String code) {
    switch (code) {
      case "personal":
        return Icons.person_outline;
      case "career":
        return Icons.work_outline;
      case "health":
        return Icons.favorite_outline;
      case "financial":
        return Icons.attach_money;
      case "learning":
        return Icons.school_outlined;
      case "spiritual":
        return Icons.self_improvement;
      case "relationships":
        return Icons.people_outline;
      default:
        // Attempt to parse int for backward compatibility (though likely won't tree shake well if strictly verified)
        // Actually, if we use dynamic IconData here, the build might still fail tree shaking optimization.
        // So we should return a static fallback.
        return Icons.category;
    }
  }
}
