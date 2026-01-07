import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/vision_item.dart';
import '../../domain/repositories/vision_board_repository.dart';
import 'vision_board_state.dart';

class VisionBoardCubit extends Cubit<VisionBoardState> {
  final VisionBoardRepository repository;

  VisionBoardCubit(this.repository) : super(VisionBoardInitial());

  @override
  void emit(VisionBoardState state) {
    if (!isClosed) {
      super.emit(state);
    }
  }

  Future<void> loadItems() async {
    emit(VisionBoardLoading());
    final result = await repository.getVisionItems();
    result.fold(
      (failure) => emit(VisionBoardError(message: failure.toString())),
      (items) => emit(VisionBoardLoaded(items: items)),
    );
  }

  Future<void> addItem(VisionItem item) async {
    if (state is VisionBoardLoaded) {
      final currentItems = (state as VisionBoardLoaded).items;
      final maxZ = currentItems.isEmpty
          ? 0
          : currentItems.fold<int>(
              0,
              (max, i) => i.zIndex > max ? i.zIndex : max,
            );

      final itemWithZ = item.copyWith(zIndex: maxZ + 1);
      final updatedItems = List<VisionItem>.from(currentItems)..add(itemWithZ);

      emit(VisionBoardLoaded(items: updatedItems)); // Optimistic

      final result = await repository.addVisionItem(itemWithZ);
      result.fold(
        (failure) {
          emit(VisionBoardError(message: failure.toString()));
          loadItems(); // Revert
        },
        (_) => null, // Success, already updated
      );
    } else {
      // Fallback if not loaded
      final result = await repository.addVisionItem(item);
      result.fold(
        (failure) => emit(VisionBoardError(message: failure.toString())),
        (_) => loadItems(),
      );
    }
  }

  Future<void> updateItem(VisionItem item) async {
    if (state is VisionBoardLoaded) {
      final currentItems = (state as VisionBoardLoaded).items;
      final updatedItems = currentItems
          .map((i) => i.id == item.id ? item : i)
          .toList();

      emit(VisionBoardLoaded(items: updatedItems)); // Optimistic

      final result = await repository.updateVisionItem(item);
      result.fold((failure) {
        emit(VisionBoardError(message: failure.toString()));
        loadItems(); // Revert
      }, (_) => null);
    }
  }

  Future<void> deleteItem(String itemId) async {
    if (state is VisionBoardLoaded) {
      final currentItems = (state as VisionBoardLoaded).items;
      final updatedItems = currentItems.where((i) => i.id != itemId).toList();

      emit(VisionBoardLoaded(items: updatedItems)); // Optimistic

      final result = await repository.deleteVisionItem(itemId);
      result.fold((failure) {
        emit(VisionBoardError(message: failure.toString()));
        loadItems(); // Revert
      }, (_) => null);
    }
  }

  Future<void> bringToFront(VisionItem item) async {
    if (state is VisionBoardLoaded) {
      final currentItems = (state as VisionBoardLoaded).items;
      if (currentItems.isEmpty) return;

      final maxZ = currentItems.fold<int>(
        0,
        (max, i) => i.zIndex > max ? i.zIndex : max,
      );

      // Always increment to ensure it goes to front even if zIndex matches max
      final updatedItem = item.copyWith(zIndex: maxZ + 1);

      final updatedList =
          currentItems.map((i) => i.id == item.id ? updatedItem : i).toList()
            ..sort((a, b) => a.zIndex.compareTo(b.zIndex));

      emit(VisionBoardLoaded(items: updatedList)); // Optimistic

      final result = await repository.updateVisionItem(updatedItem);
      result.fold((failure) {
        emit(VisionBoardError(message: failure.toString()));
        loadItems(); // Revert
      }, (_) => null);
    }
  }
}
