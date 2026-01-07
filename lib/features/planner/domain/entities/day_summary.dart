import 'package:equatable/equatable.dart';

class DaySummary extends Equatable {
  final DateTime date;
  final bool isDayEnough;

  const DaySummary({required this.date, this.isDayEnough = false});

  DaySummary copyWith({DateTime? date, bool? isDayEnough}) {
    return DaySummary(
      date: date ?? this.date,
      isDayEnough: isDayEnough ?? this.isDayEnough,
    );
  }

  @override
  List<Object?> get props => [date, isDayEnough];
}
