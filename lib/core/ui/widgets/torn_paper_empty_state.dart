import 'package:flutter/material.dart';
import 'torn_paper_card.dart';

class TornPaperEmptyState extends StatelessWidget {
  final String message;
  final IconData? icon;
  final Color? iconColor;

  const TornPaperEmptyState({
    super.key,
    required this.message,
    this.icon,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: TornPaperCard(
          color: Colors.white,
          elevation: 2,
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 48,
                  color:
                      iconColor?.withValues(alpha: 0.5) ??
                      Colors.grey.withValues(alpha: 0.5),
                ),
                const SizedBox(height: 16),
              ],
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.black54,
                  height: 1.5,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
