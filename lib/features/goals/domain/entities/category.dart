import 'package:equatable/equatable.dart';
import 'goal.dart';

class Category extends Equatable {
  final String id;
  final String name;
  final String iconCode; // Store icon as string code point or name
  final List<Goal> goals;

  const Category({
    required this.id,
    required this.name,
    required this.iconCode,
    this.goals = const [],
  });

  // Computed progress
  double get progress {
    if (goals.isEmpty) return 0.0;
    // Max score per goal is 4 (Done)
    final totalPossible = goals.length * 4;
    final currentScore = goals.fold(
      0,
      (sum, goal) => sum + (goal.statusLevel < 0 ? 0 : goal.statusLevel),
    );
    return currentScore / totalPossible;
  }

  Category copyWith({
    String? id,
    String? name,
    String? iconCode,
    List<Goal>? goals,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      iconCode: iconCode ?? this.iconCode,
      goals: goals ?? this.goals,
    );
  }

  @override
  List<Object> get props => [id, name, iconCode, goals];
}
