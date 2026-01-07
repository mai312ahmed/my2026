import 'dart:math';
import 'package:flutter/material.dart';

class RightSidedTornPaperClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    final random = Random(42); // Fixed seed

    // Start Top-Left
    path.moveTo(0, 0);

    // Top Edge (Straight)
    path.lineTo(size.width, 0);

    // Right Edge (Torn)
    double y = 0;
    while (y < size.height) {
      y += 2.0 + random.nextDouble() * 8.0;
      double x = size.width - (random.nextDouble() * 5.0);
      if (y > size.height) y = size.height;
      path.lineTo(x, y);
    }

    // Bottom Edge (Straight)
    path.lineTo(0, size.height);

    // Left Edge (Straight)
    path.lineTo(0, 0);

    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
