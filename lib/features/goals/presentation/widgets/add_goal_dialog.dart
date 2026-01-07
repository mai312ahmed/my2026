import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/goal.dart';
import '../bloc/goals_cubit.dart';

class AddGoalDialog extends StatefulWidget {
  final List<Category> allCategories;
  final Goal? goalToEdit;
  final String? categoryId;
  final int selectedMonth;

  const AddGoalDialog({
    super.key,
    required this.allCategories,
    this.goalToEdit,
    this.categoryId,
    required this.selectedMonth,
  });

  @override
  State<AddGoalDialog> createState() => _AddGoalDialogState();
}

class _AddGoalDialogState extends State<AddGoalDialog> {
  late TextEditingController _titleController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.goalToEdit?.title ?? "",
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _addNewGoal(Goal goal, String catId) async {
    if (!mounted) return;
    final cat = widget.allCategories.firstWhere((c) => c.id == catId);
    final updatedGoals = List<Goal>.from(cat.goals)..add(goal);
    await context.read<GoalsCubit>().updateCategory(
      cat.copyWith(goals: updatedGoals),
    );
  }

  Future<void> _updateGoalValueComplete(Goal updatedGoal, String catId) async {
    if (!mounted) return;
    final cat = widget.allCategories.firstWhere((c) => c.id == catId);
    final updatedGoals = cat.goals
        .map((g) => g.id == updatedGoal.id ? updatedGoal : g)
        .toList();
    await context.read<GoalsCubit>().updateCategory(
      cat.copyWith(goals: updatedGoals),
    );
  }

  @override
  Widget build(BuildContext context) {
    // If no category selected (should not happen with new flow), return.
    String selectedCatId =
        widget.categoryId ??
        (widget.allCategories.isNotEmpty ? widget.allCategories.first.id : "");

    if (selectedCatId.isEmpty) return const SizedBox.shrink();

    int formMonth = widget.goalToEdit?.month ?? widget.selectedMonth;

    return AlertDialog(
      title: Text(
        widget.goalToEdit != null ? "Edit Goal" : "New Goal",
        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
          fontSize: 32,
          color: const Color(0xFF4E342E), // Charcoal
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: "Goal Title",
                hintText: "e.g. Read Books",
              ),
              autofocus: true,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: () async {
            if (_titleController.text.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Please enter a goal title")),
              );
              return;
            }

            // Safe resolution of category ID
            final catIdToUse =
                widget.categoryId ??
                (widget.allCategories.isNotEmpty
                    ? widget.allCategories.first.id
                    : "");

            if (catIdToUse.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Error: No category selected")),
              );
              return;
            }

            try {
              if (widget.goalToEdit != null) {
                await _updateGoalValueComplete(
                  widget.goalToEdit!.copyWith(
                    title: _titleController.text,
                    month: formMonth,
                  ),
                  catIdToUse,
                );
              } else {
                final newGoal = Goal(
                  id: const Uuid().v4(),
                  title: _titleController.text,
                  statusLevel: -1,
                  month: formMonth,
                );
                await _addNewGoal(newGoal, catIdToUse);
              }
              if (context.mounted) {
                Navigator.pop(context);
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Error saving goal: $e")),
                );
              }
            }
          },
          child: const Text("Save"),
        ),
      ],
    );
  }
}
