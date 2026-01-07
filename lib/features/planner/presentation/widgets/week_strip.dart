import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:my2026/core/theme/app_theme.dart';
import 'package:my2026/core/ui/widgets/torn_paper_card.dart';

class WeekStrip extends StatefulWidget {
  final DateTime selectedDate;
  final Function(DateTime) onDateSelected;

  const WeekStrip({
    super.key,
    required this.selectedDate,
    required this.onDateSelected,
  });

  @override
  State<WeekStrip> createState() => _WeekStripState();
}

class _WeekStripState extends State<WeekStrip> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _firstItemKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scrollController.hasClients) {
        _scrollToDayImmediate(widget.selectedDate);
      }
    });
  }

  @override
  void didUpdateWidget(covariant WeekStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDate != widget.selectedDate) {
      _scrollToDay(widget.selectedDate);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToDayImmediate(DateTime date) {
    if (!_scrollController.hasClients) return;

    // Measure actual item width from first item
    double actualItemWidth = 93.0; // fallback based on measurement
    if (_firstItemKey.currentContext != null) {
      final RenderBox? box =
          _firstItemKey.currentContext!.findRenderObject() as RenderBox?;
      if (box != null) {
        actualItemWidth = box.size.width;
      }
    }

    final dayIndex = date.day - 1;
    final screenWidth = MediaQuery.of(context).size.width;
    final maxScroll = _scrollController.position.maxScrollExtent;

    // Calculate offset to center the selected day
    final targetOffset =
        (dayIndex * actualItemWidth) -
        (screenWidth / 2) +
        (actualItemWidth / 2);
    final clampedOffset = targetOffset.clamp(0.0, maxScroll);

    // Scroll to position
    Future.delayed(const Duration(milliseconds: 50), () {
      if (_scrollController.hasClients && mounted) {
        _scrollController.jumpTo(clampedOffset);
      }
    });
  }

  void _scrollToDay(DateTime date) {
    if (!_scrollController.hasClients) return;

    // Measure actual item width from first item
    double actualItemWidth = 93.0; // fallback based on measurement
    if (_firstItemKey.currentContext != null) {
      final RenderBox? box =
          _firstItemKey.currentContext!.findRenderObject() as RenderBox?;
      if (box != null) {
        actualItemWidth = box.size.width;
      }
    }

    final dayIndex = date.day - 1;
    final screenWidth = MediaQuery.of(context).size.width;
    final maxScroll = _scrollController.position.maxScrollExtent;

    // Calculate offset to center the selected day
    final targetOffset =
        (dayIndex * actualItemWidth) -
        (screenWidth / 2) +
        (actualItemWidth / 2);
    final clampedOffset = targetOffset.clamp(0.0, maxScroll);

    _scrollController.animateTo(
      clampedOffset,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateUtils.getDaysInMonth(
      widget.selectedDate.year,
      widget.selectedDate.month,
    );

    return Container(
      height: 100,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: ListView.builder(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        itemCount: daysInMonth,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        physics: const BouncingScrollPhysics(),
        itemBuilder: (context, index) {
          final date = DateTime(
            widget.selectedDate.year,
            widget.selectedDate.month,
            index + 1,
          );
          final isSelected = DateUtils.isSameDay(date, widget.selectedDate);

          return Container(
            key: index == 0 ? _firstItemKey : null, // Add key to first item
            margin: const EdgeInsets.symmetric(horizontal: 6),
            child: TornPaperCard(
              onTap: () => widget.onDateSelected(date),
              color: isSelected ? AppTheme.primaryColor : Colors.white,
              elevation: isSelected ? 4 : 2,
              padding: const EdgeInsets.all(8),
              child: SizedBox(
                width: 65,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      DateFormat('E').format(date).substring(0, 3),
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: isSelected ? Colors.white : Colors.grey,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      date.day.toString(),
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: isSelected ? Colors.white : Colors.black87,
                            fontSize: 22,
                          ),
                    ),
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
