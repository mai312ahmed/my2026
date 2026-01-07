import 'package:equatable/equatable.dart';
import '../../domain/entities/memory.dart';

abstract class MemoriesState extends Equatable {
  const MemoriesState();

  @override
  List<Object> get props => [];
}

class MemoriesInitial extends MemoriesState {}

class MemoriesLoading extends MemoriesState {}

class MemoriesLoaded extends MemoriesState {
  final List<Memory> memories;

  const MemoriesLoaded(this.memories);

  @override
  List<Object> get props => [memories];
}

class MemoriesError extends MemoriesState {
  final String message;

  const MemoriesError(this.message);

  @override
  List<Object> get props => [message];
}
