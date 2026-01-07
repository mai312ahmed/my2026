import 'package:equatable/equatable.dart';

class Memory extends Equatable {
  final String id;
  final String imagePath;
  final String caption;
  final DateTime date;
  final int stickerIndex;

  const Memory({
    required this.id,
    required this.imagePath,
    required this.caption,
    required this.date,
    this.stickerIndex = 0,
  });

  @override
  List<Object?> get props => [id, imagePath, caption, date, stickerIndex];
}
