import 'package:hive/hive.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/day_summary.dart';

part 'day_summary_model.g.dart';

@HiveType(typeId: 6)
class DaySummaryModel extends Equatable {
  @HiveField(0)
  final DateTime date;
  @HiveField(4)
  final bool isDayEnough;

  const DaySummaryModel({required this.date, required this.isDayEnough});

  factory DaySummaryModel.fromEntity(DaySummary entity) {
    return DaySummaryModel(date: entity.date, isDayEnough: entity.isDayEnough);
  }

  DaySummary toEntity() {
    return DaySummary(date: date, isDayEnough: isDayEnough);
  }

  @override
  List<Object?> get props => [date, isDayEnough];
}
