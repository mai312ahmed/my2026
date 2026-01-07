import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../domain/enums/task_repetition.dart';
import '../../domain/entities/task.dart';
import '../bloc/planner_cubit.dart';

class AddTaskDialog extends StatefulWidget {
  final DateTime selectedDate;
  final Task? taskToEdit;

  const AddTaskDialog({super.key, required this.selectedDate, this.taskToEdit});

  @override
  State<AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<AddTaskDialog> {
  late TextEditingController _controller;
  late TaskRepetition _repetition;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.taskToEdit?.title ?? "");
    _repetition = widget.taskToEdit?.repetition ?? TaskRepetition.none;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFFFDFBF7),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(2)),
      ),
      title: Text(
        widget.taskToEdit != null ? "Edit Task" : "New Task",
        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
          fontSize: 32, // Adjust size for dialog
          color: const Color(0xFF4E342E), // Charcoal
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _controller,
            decoration: const InputDecoration(
              hintText: "What do you need to do?",
              border: UnderlineInputBorder(),
            ),
            autofocus: true,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<TaskRepetition>(
            initialValue: _repetition,
            decoration: const InputDecoration(
              labelText: "Repeat",
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(
                value: TaskRepetition.none,
                child: Text("No Repeat"),
              ),
              DropdownMenuItem(
                value: TaskRepetition.daily,
                child: Text("Daily"),
              ),
              DropdownMenuItem(
                value: TaskRepetition.weekly,
                child: Text("Weekly"),
              ),
            ],
            onChanged: (val) {
              if (val != null) setState(() => _repetition = val);
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: () async {
            if (_controller.text.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("What do you need to do?")),
              );
              return;
            }

            try {
              if (widget.taskToEdit != null) {
                final updatedTask = widget.taskToEdit!.copyWith(
                  title: _controller.text,
                  repetition: _repetition,
                );
                await context.read<PlannerCubit>().updateTask(updatedTask);
              } else {
                final newTask = Task(
                  id: const Uuid().v4(),
                  title: _controller.text,
                  isCompleted: false,
                  date: widget.selectedDate,
                  repetition: _repetition,
                );
                await context.read<PlannerCubit>().addTask(newTask);
              }
              if (context.mounted) {
                Navigator.pop(context);
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Error saving task: $e")),
                );
              }
            }
          },
          child: Text(widget.taskToEdit != null ? "Save" : "Add"),
        ),
      ],
    );
  }
}
