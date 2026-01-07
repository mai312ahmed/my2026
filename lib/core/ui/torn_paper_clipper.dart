import 'package:flutter/material.dart';

import 'dart:math';

class TornPaperClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    final random = Random(42); // Fixed seed for consistent "randomness"

    path.moveTo(0, 0);

    // 1. Top Edge (Left -> Right)
    double x = 0;
    double y = 0;
    while (x < size.width) {
      x += 2.0 + random.nextDouble() * 8.0;
      y = random.nextDouble() * 5.0;
      if (x > size.width) x = size.width;
      path.lineTo(x, y);
    }

    // 2. Right Edge (Top -> Bottom)
    y = 0;
    while (y < size.height) {
      y += 2.0 + random.nextDouble() * 8.0;
      x = size.width - (random.nextDouble() * 5.0);
      if (y > size.height) y = size.height;
      path.lineTo(x, y);
    }

    // 3. Bottom Edge (Right -> Left)
    x = size.width;
    while (x > 0) {
      x -= 2.0 + random.nextDouble() * 8.0;
      y = size.height - (random.nextDouble() * 5.0);
      if (x < 0) x = 0;
      path.lineTo(x, y);
    }

    // 4. Left Edge (Bottom -> Top)
    y = size.height;
    while (y > 0) {
      y -= 2.0 + random.nextDouble() * 8.0;
      x = random.nextDouble() * 5.0;
      if (y < 0) y = 0;
      path.lineTo(x, y);
    }

    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
