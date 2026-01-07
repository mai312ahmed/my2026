import 'package:equatable/equatable.dart';
import '../../domain/entities/vision_item.dart';

abstract class VisionBoardState extends Equatable {
  const VisionBoardState();

  @override
  List<Object> get props => [];
}

class VisionBoardInitial extends VisionBoardState {}

class VisionBoardLoading extends VisionBoardState {}

class VisionBoardLoaded extends VisionBoardState {
  final List<VisionItem> items;
  const VisionBoardLoaded({required this.items});

  @override
  List<Object> get props => [items];
}

class VisionBoardError extends VisionBoardState {
  final String message;
  const VisionBoardError({required this.message});

  @override
  List<Object> get props => [message];
}
