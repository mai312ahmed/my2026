import 'package:equatable/equatable.dart';

class Goal extends Equatable {
  final String id;
  final String title;

  // Status Level:
  // 0: None 😢
  // 1: Little 🙁
  // 2: Half 😐
  // 3: More 🙂
  // 4: Done 🤩
  final int statusLevel;

  // 1-12. If validation enforces it, we can make it non-nullable.
  // The user wants strictly monthly. We can assume 1-12.
  final int month;

  const Goal({
    required this.id,
    required this.title,
    this.statusLevel = 0,
    required this.month,
  });

  Goal copyWith({String? id, String? title, int? statusLevel, int? month}) {
    return Goal(
      id: id ?? this.id,
      title: title ?? this.title,
      statusLevel: statusLevel ?? this.statusLevel,
      month: month ?? this.month,
    );
  }

  @override
  List<Object?> get props => [id, title, statusLevel, month];
}
