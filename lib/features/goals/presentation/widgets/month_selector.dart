import 'package:flutter/material.dart';
import 'package:my2026/core/theme/app_theme.dart';

class MonthSelector extends StatefulWidget {
  final int selectedMonth;
  final Function(int) onMonthSelected;

  const MonthSelector({
    super.key,
    required this.selectedMonth,
    required this.onMonthSelected,
  });

  @override
  State<MonthSelector> createState() => _MonthSelectorState();
}

class _MonthSelectorState extends State<MonthSelector> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToMonth(widget.selectedMonth);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToMonth(int month) {
    if (_scrollController.hasClients) {
      // Approximate width per item: 32 (padding) + ~30 (text) + 8 (separator) + borders = ~72.0
      const itemWidth = 72.0;
      final screenWidth = MediaQuery.of(context).size.width;

      double targetOffset =
          ((month - 1) * itemWidth) - (screenWidth / 2) + (itemWidth / 2);

      if (targetOffset < 0) targetOffset = 0;

      _scrollController.jumpTo(targetOffset);
    }
  }

  String _getMonthShortName(int month) {
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: ListView.separated(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        itemCount: 12, // Show all months
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final month = index + 1;
          final currentRealMonth = DateTime.now().month;

          // Lock if month is arguably "too far in future" relative to now.
          // Logic: If month > current + 2, it's locked.
          final isLocked = month > currentRealMonth + 2;

          final isSelected = widget.selectedMonth == month;
          final label = _getMonthShortName(month);

          return GestureDetector(
            onTap: isLocked
                ? () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          "Stay present! Plan for the near future. \uD83D\uDC23",
                        ), // Chick emoji
                        duration: Duration(seconds: 1),
                      ),
                    );
                  }
                : () => widget.onMonthSelected(month),
            child: Opacity(
              opacity: isLocked ? 0.5 : 1.0,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.primaryColor
                      : (isLocked ? Colors.grey.shade200 : Colors.white),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? AppTheme.primaryColor
                        : Colors.grey.shade300,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppTheme.primaryColor.withValues(alpha: 0.3),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : [],
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : (isLocked ? Colors.grey : Colors.black87),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (isLocked) ...[
                      const SizedBox(width: 4),
                      Icon(
                        Icons.lock_outline,
                        size: 14,
                        color: isLocked ? Colors.grey : Colors.black54,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
