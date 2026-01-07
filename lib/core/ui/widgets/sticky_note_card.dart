import 'package:flutter/material.dart';

class StickyNoteCard extends StatelessWidget {
  final Widget child;
  final Color color;
  final double angle;

  const StickyNoteCard({
    super.key,
    required this.child,
    this.color = const Color(0xFFFFF7D1), // Default pastel yellow
    this.angle = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        decoration: BoxDecoration(
          color: color,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 4,
              offset: const Offset(2, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16.0),
        child: child, // No clip/shape, just a square-ish note
      ),
    );
  }
}
