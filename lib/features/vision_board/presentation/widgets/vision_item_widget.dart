import 'dart:io';
import 'package:flutter/material.dart';
import '../../domain/entities/vision_item.dart';
import '../../../../core/ui/widgets/torn_paper_card.dart';

class VisionItemWidget extends StatefulWidget {
  final VisionItem item;
  final Function(VisionItem) onUpdate;
  final VoidCallback onDragStart;
  final Function(DraggableDetails) onDragEnd;
  final VoidCallback? onDoubleTap;

  const VisionItemWidget({
    super.key,
    required this.item,
    required this.onUpdate,
    required this.onDragStart,
    required this.onDragEnd,
    this.onDoubleTap,
  });

  @override
  State<VisionItemWidget> createState() => _VisionItemWidgetState();
}

class _VisionItemWidgetState extends State<VisionItemWidget> {
  double _baseScale = 1.0;
  double _baseRotation = 0.0;
  double _startX = 0.0;
  double _startY = 0.0;

  @override
  Widget build(BuildContext context) {
    // Ensure valid aspect ratio
    final double ratio = (widget.item.aspectRatio <= 0)
        ? 1.0
        : widget.item.aspectRatio;

    // Calculate actual dimensions based on scale
    final double width = 150 * widget.item.scale;
    final double height = width / ratio;

    return GestureDetector(
      onDoubleTap: widget.onDoubleTap,
      onScaleStart: (details) {
        _baseScale = widget.item.scale;
        _baseRotation = widget.item.rotation;
        _startX = widget.item.x;
        _startY = widget.item.y;
      },
      onScaleUpdate: (details) {
        final newScale = (_baseScale * details.scale).clamp(0.5, 5.0);
        final newRotation = _baseRotation + details.rotation;

        // Calculate size difference relative to start of gesture
        final startWidth = 150 * _baseScale;
        final currentWidth = 150 * newScale;
        final widthDiff = currentWidth - startWidth;

        // Calculate height diff based on radio
        final heightDiff = widthDiff / ratio;

        // Adjust position to keep center stable
        // We shift top-left by half the growth
        final newX = _startX - (widthDiff / 2);
        final newY = _startY - (heightDiff / 2);

        widget.onUpdate(
          widget.item.copyWith(
            scale: newScale,
            rotation: newRotation,
            x: newX,
            y: newY,
          ),
        );
      },
      child: LongPressDraggable<VisionItem>(
        data: widget.item,
        feedback: _buildContent(width, height, isDragging: true),
        childWhenDragging: Opacity(
          opacity: 0.5,
          child: _buildContent(width, height),
        ),
        onDragStarted: widget.onDragStart,
        onDragEnd: widget.onDragEnd,
        child: _buildContent(width, height),
      ),
    );
  }

  Widget _buildContent(double width, double height, {bool isDragging = false}) {
    return Transform.rotate(
      angle: widget.item.rotation,
      child: TornPaperCard(
        color: Colors.white,
        elevation: isDragging ? 16 : 8,
        padding: const EdgeInsets.all(12.0),
        child: Image.file(
          File(widget.item.imagePath),
          width: width,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (ctx, err, stack) => SizedBox(
            width: width,
            height: height,
            child: const Icon(Icons.broken_image),
          ),
        ),
      ),
    );
  }
}
