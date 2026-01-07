import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:my2026/core/theme/app_theme.dart';
import 'package:my2026/core/ui/widgets/torn_paper_card.dart';

class GoalsHeader extends StatelessWidget {
  final int totalGoals;
  final double progress;
  final bool isPastMonth;

  const GoalsHeader({
    super.key,
    required this.totalGoals,
    required this.progress,
    this.isPastMonth = false,
  });

  String _getMotivationalQuote(double progress) {
    if (progress == 0) return "Start small, dream big! \u2728";
    if (progress < 0.3) return "Great start! Keep going! \uD83D\uDE80";
    if (progress < 0.7) return "You're making progress! \uD83D\uDCAA";
    if (progress < 1.0) return "Almost there! \uD83C\uDFC1";
    return "Amazing job! \uD83C\uDF1F";
  }

  String _getPastMotivationalQuote() {
    return "Looking back helps us move forward.";
  }

  @override
  Widget build(BuildContext context) {
    return TornPaperCard(
      color: Colors.white,
      elevation: 6,
      child: Container(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isPastMonth ? "Past Reflections" : "Monthly Progress",
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 32,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (isPastMonth)
                    Text(
                      _getPastMotivationalQuote(),
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontStyle: FontStyle.italic,
                        color: Colors.black87,
                      ),
                    )
                  else ...[
                    Text(
                      "$totalGoals active goals this month",
                      style: Theme.of(
                        context,
                      ).textTheme.bodyLarge?.copyWith(fontSize: 20),
                    ),
                    const SizedBox(height: 12),
                    if (totalGoals > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.secondaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppTheme.secondaryColor.withValues(
                              alpha: 0.3,
                            ),
                          ),
                        ),
                        child: Text(
                          _getMotivationalQuote(progress),
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: AppTheme.secondaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                  ],
                ],
              ),
            ),
            if (!isPastMonth)
              CircularPercentIndicator(
                radius: 50.0,
                lineWidth: 8.0,
                percent: progress,
                center: Text(
                  "${(progress * 100).toInt()}%",
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                    color: AppTheme.charcoalColor,
                  ),
                ),
                progressColor: AppTheme.primaryColor,
                backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                circularStrokeCap: CircularStrokeCap.round,
                animation: true,
              )
            else
              Padding(
                padding: const EdgeInsets.only(left: 16.0),
                child: Icon(
                  Icons.auto_awesome,
                  size: 48,
                  color: AppTheme.primaryColor.withValues(alpha: 0.3),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
