import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/goal_repository.dart';
import 'goals_state.dart';

class GoalsCubit extends Cubit<GoalsState> {
  final GoalRepository repository;

  GoalsCubit(this.repository) : super(GoalsInitial());

  @override
  void emit(GoalsState state) {
    if (!isClosed) {
      super.emit(state);
    }
  }

  Future<void> loadGoals() async {
    emit(GoalsLoading());
    final result = await repository.getCategories();
    result.fold(
      (failure) => emit(GoalsError(message: failure.toString())),
      (categories) => emit(GoalsLoaded(categories: categories)),
    );
  }

  Future<void> addCategory(Category category) async {
    final result = await repository.addCategory(category);
    result.fold(
      (failure) => emit(GoalsError(message: failure.toString())),
      (_) => loadGoals(),
    );
  }

  Future<void> updateCategory(Category category) async {
    final result = await repository.updateCategory(category);
    result.fold(
      (failure) => emit(GoalsError(message: failure.toString())),
      (_) => loadGoals(),
    );
  }

  Future<void> deleteCategory(String categoryId) async {
    final result = await repository.deleteCategory(categoryId);
    result.fold(
      (failure) => emit(GoalsError(message: failure.toString())),
      (_) => loadGoals(),
    );
  }
}
