import 'package:flutter/material.dart';

class VisionBoardMenuButton extends StatelessWidget {
  const VisionBoardMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 16,
      left: 16,
      child: Builder(
        builder: (context) {
          return FloatingActionButton.small(
            backgroundColor: Colors.white.withValues(alpha: 0.8),
            elevation: 2,
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
            child: const Icon(Icons.menu, color: Colors.black87),
          );
        },
      ),
    );
  }
}
