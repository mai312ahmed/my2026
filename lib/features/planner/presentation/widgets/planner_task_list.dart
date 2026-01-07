import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my2026/core/theme/app_theme.dart';
import 'package:my2026/core/ui/widgets/torn_paper_card.dart';
import '../../domain/entities/task.dart';
import '../bloc/planner_cubit.dart';
import '../bloc/planner_state.dart';
import 'add_task_dialog.dart';

class PlannerTaskList extends StatelessWidget {
  final DateTime selectedDate;
  final PlannerLoaded state;

  const PlannerTaskList({
    super.key,
    required this.selectedDate,
    required this.state,
  });

  bool _isDateInPast(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final inputDate = DateTime(date.year, date.month, date.day);
    return inputDate.isBefore(today);
  }

  void _showTaskOptions(BuildContext context, Task task) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final taskDate = DateTime(task.date.year, task.date.month, task.date.day);
    final isFuture = taskDate.isAfter(today);

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFFDFBF7),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit, color: AppTheme.secondaryColor),
              title: Text(
                "Edit Task",
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              onTap: () {
                Navigator.pop(ctx);
                showDialog(
                  context: context,
                  builder: (_) => BlocProvider.value(
                    value: context.read<PlannerCubit>(),
                    child: AddTaskDialog(
                      selectedDate: selectedDate,
                      taskToEdit: task,
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.forward,
                color: AppTheme.secondaryColor,
              ),
              title: Text(
                "Move to Tomorrow",
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              onTap: () {
                Navigator.pop(ctx);
                final nextDay = task.date.add(const Duration(days: 1));
                final updatedTask = task.copyWith(date: nextDay);
                context.read<PlannerCubit>().updateTask(updatedTask);
              },
            ),
            if (isFuture)
              ListTile(
                leading: const Icon(
                  Icons.arrow_back,
                  color: AppTheme.secondaryColor,
                ),
                title: Text(
                  "Move to Previous Day",
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  final prevDay = task.date.subtract(const Duration(days: 1));
                  final updatedTask = task.copyWith(date: prevDay);
                  context.read<PlannerCubit>().updateTask(updatedTask);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tasks = state.tasks;
    if (tasks.isEmpty) {
      final isPast = _isDateInPast(selectedDate);
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TornPaperCard(
              color: Colors.white,
              elevation: 2,
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  Icon(
                    isPast ? Icons.spa_outlined : Icons.wb_sunny_outlined,
                    size: 48,
                    color: (isPast ? Colors.purple : Colors.orange).withValues(
                      alpha: 0.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isPast ? "Rest day. \u2728" : "Nothing planned yet...",
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.black54,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        // White background for all tasks
        final color = Colors.white;

        final child = Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: TornPaperCard(
            color: color,
            elevation: 2,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              leading: Builder(
                builder: (context) {
                  final now = DateTime.now();
                  final today = DateTime(now.year, now.month, now.day);
                  final taskDate = DateTime(
                    task.date.year,
                    task.date.month,
                    task.date.day,
                  );
                  final isFuture = taskDate.isAfter(today);
                  final isPast = _isDateInPast(selectedDate);

                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Priority star icon
                      GestureDetector(
                        onTap: (isFuture || isPast)
                            ? null // Disabled, no action
                            : () {
                                context.read<PlannerCubit>().toggleTaskPriority(
                                  task,
                                );
                              },
                        child: Icon(
                          task.isPriority ? Icons.star : Icons.star_outline,
                          color: (isFuture || isPast)
                              ? Colors.grey.withValues(alpha: 0.3)
                              : (task.isPriority
                                    ? Colors.amber
                                    : Colors.grey.withValues(alpha: 0.5)),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Checkbox
                      GestureDetector(
                        onTap: (isFuture || isPast)
                            ? null // Disabled, no action
                            : () {
                                context
                                    .read<PlannerCubit>()
                                    .toggleTaskCompletion(task);
                              },
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: (isFuture || isPast)
                                  ? Colors.grey.withValues(alpha: 0.3)
                                  : (task.isCompleted
                                        ? AppTheme.primaryColor
                                        : Colors.grey),
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(8),
                            color: (isFuture || isPast)
                                ? Colors.grey.withValues(alpha: 0.1)
                                : null,
                          ),
                          child: task.isCompleted
                              ? Icon(
                                  Icons.check,
                                  size: 20,
                                  color: isPast
                                      ? Colors.grey
                                      : AppTheme.primaryColor,
                                )
                              : null,
                        ),
                      ),
                    ],
                  );
                },
              ),
              onLongPress: _isDateInPast(selectedDate)
                  ? null
                  : () => _showTaskOptions(context, task),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      decoration: task.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                      color: task.isCompleted || _isDateInPast(selectedDate)
                          ? Colors.grey
                          : Colors.black87,
                      fontSize: 20,
                    ),
                  ),
                  if (task.linkedGoalTitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        "Linked to: ${task.linkedGoalTitle}",
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.secondaryColor,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );

        if (_isDateInPast(selectedDate)) {
          return child;
        }

        return Dismissible(
          key: Key(task.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            color: Colors.red.withValues(alpha: 0.2),
            child: const Icon(Icons.delete, color: Colors.red),
          ),
          onDismissed: (_) {
            context.read<PlannerCubit>().deleteTask(task.id);
          },
          child: child,
        );
      },
    );
  }
}
