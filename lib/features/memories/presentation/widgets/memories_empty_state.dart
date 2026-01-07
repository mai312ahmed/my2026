import 'package:flutter/material.dart';
import '../../../../core/ui/widgets/torn_paper_empty_state.dart';

class MemoriesEmptyState extends StatelessWidget {
  const MemoriesEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return const TornPaperEmptyState(
      message: "No memories yet.\nCapture moments to remember!",
      icon: Icons.photo_library_outlined,
      iconColor: Colors.grey,
    );
  }
}
