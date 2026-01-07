import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/memories_repository.dart';
import '../../domain/entities/memory.dart';
import 'memories_state.dart';

class MemoriesCubit extends Cubit<MemoriesState> {
  final MemoriesRepository repository;

  MemoriesCubit(this.repository) : super(MemoriesInitial());

  @override
  void emit(MemoriesState state) {
    if (!isClosed) {
      super.emit(state);
    }
  }

  Future<void> loadMemories() async {
    emit(MemoriesLoading());
    final result = await repository.getMemories();
    result.fold((error) => emit(MemoriesError(error.toString())), (memories) {
      // Sort by date descending (newest first)
      final sortedMemories = List<Memory>.from(memories)
        ..sort((a, b) => b.date.compareTo(a.date));
      emit(MemoriesLoaded(sortedMemories));
    });
  }

  Future<void> addMemory(Memory memory) async {
    if (state is MemoriesLoaded) {
      final currentMemories = (state as MemoriesLoaded).memories;
      // Insert at the beginning
      final updatedMemories = List<Memory>.from(currentMemories)
        ..insert(0, memory);

      // Optimistic
      emit(MemoriesLoaded(updatedMemories));

      final result = await repository.addMemory(memory);
      result.fold((error) {
        emit(MemoriesError(error.toString()));
        loadMemories(); // Revert
      }, (_) => null);
    } else {
      final result = await repository.addMemory(memory);
      result.fold(
        (error) => emit(MemoriesError(error.toString())),
        (_) => loadMemories(),
      );
    }
  }

  Future<void> deleteMemory(String id) async {
    if (state is MemoriesLoaded) {
      final currentMemories = (state as MemoriesLoaded).memories;
      final updatedMemories = currentMemories.where((m) => m.id != id).toList();

      // Optimistic
      emit(MemoriesLoaded(updatedMemories));

      final result = await repository.deleteMemory(id);
      result.fold((error) {
        emit(MemoriesError(error.toString()));
        loadMemories(); // Revert
      }, (_) => null);
    }
  }
}
