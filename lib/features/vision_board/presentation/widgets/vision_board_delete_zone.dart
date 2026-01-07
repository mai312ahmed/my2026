import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/vision_item.dart';
import '../bloc/vision_board_cubit.dart';

class VisionBoardDeleteZone extends StatefulWidget {
  final bool isVisible;
  final Function(bool) onHover;

  const VisionBoardDeleteZone({
    super.key,
    required this.isVisible,
    required this.onHover,
  });

  @override
  State<VisionBoardDeleteZone> createState() => _VisionBoardDeleteZoneState();
}

class _VisionBoardDeleteZoneState extends State<VisionBoardDeleteZone> {
  bool _isInDeleteZone = false;

  @override
  Widget build(BuildContext context) {
    if (!widget.isVisible) return const SizedBox.shrink();

    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      height: 120,
      child: DragTarget<VisionItem>(
        onWillAcceptWithDetails: (details) {
          setState(() => _isInDeleteZone = true);
          widget.onHover(true);
          return true;
        },
        onLeave: (data) {
          setState(() => _isInDeleteZone = false);
          widget.onHover(false);
        },
        onAcceptWithDetails: (details) {
          context.read<VisionBoardCubit>().deleteItem(details.data.id);
        },
        builder: (context, candidateData, rejectedData) {
          return Container(
            color: _isInDeleteZone
                ? Colors.red.withValues(alpha: 0.2)
                : AppTheme.secondaryColor.withValues(alpha: 0.1),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.delete_outline,
                    color: _isInDeleteZone ? Colors.red : AppTheme.primaryColor,
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Drag here to delete",
                    style: TextStyle(
                      color: _isInDeleteZone
                          ? Colors.red
                          : AppTheme.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
