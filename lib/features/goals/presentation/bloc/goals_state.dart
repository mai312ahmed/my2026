import 'package:equatable/equatable.dart';
import '../../domain/entities/category.dart';

abstract class GoalsState extends Equatable {
  const GoalsState();

  @override
  List<Object> get props => [];
}

class GoalsInitial extends GoalsState {}

class GoalsLoading extends GoalsState {}

class GoalsLoaded extends GoalsState {
  final List<Category> categories;
  const GoalsLoaded({required this.categories});

  @override
  List<Object> get props => [categories];
}

class GoalsError extends GoalsState {
  final String message;
  const GoalsError({required this.message});

  @override
  List<Object> get props => [message];
}
