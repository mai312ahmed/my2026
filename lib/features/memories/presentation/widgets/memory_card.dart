import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../core/ui/widgets/torn_paper_card.dart';
import '../../domain/entities/memory.dart';
import 'package:intl/intl.dart';

class MemoryCard extends StatelessWidget {
  final Memory memory;
  final VoidCallback onDelete;

  const MemoryCard({super.key, required this.memory, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: GestureDetector(
        onLongPress: _showDeleteDialog(context),
        child: TornPaperCard(
          color: Colors.white,
          elevation: 4,
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Image with Sticker
              Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: Image.file(
                      File(memory.imagePath),
                      fit: BoxFit.fitWidth,
                      width: double.infinity,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 250,
                          color: Colors.grey[200],
                          child: const Icon(
                            Icons.broken_image,
                            color: Colors.grey,
                          ),
                        );
                      },
                    ),
                  ),
                  // Sticker
                  Positioned(
                    top: -15,
                    right: -15,
                    child: Transform.rotate(
                      angle: 0.1,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 4,
                              offset: const Offset(2, 2),
                            ),
                          ],
                        ),
                        // Using a Stack to simulate a stroke/border around the Icon
                        child: Stack(
                          children: [
                            // Stroke (Simulated by slightly larger white icon behind, or multiple shadows)
                            // A better approach for "Sticker" feel is a Container with white background if shape matches,
                            // but for Icons, we can use Shadows to simulate text stroke:
                            Text(
                              _getEmoji(memory.stickerIndex),
                              style: const TextStyle(
                                fontSize: 48,
                                shadows: [
                                  Shadow(
                                    color: Colors.white,
                                    blurRadius: 0,
                                    offset: Offset(-2, -2),
                                  ),
                                  Shadow(
                                    color: Colors.white,
                                    blurRadius: 0,
                                    offset: Offset(2, -2),
                                  ),
                                  Shadow(
                                    color: Colors.white,
                                    blurRadius: 0,
                                    offset: Offset(2, 2),
                                  ),
                                  Shadow(
                                    color: Colors.white,
                                    blurRadius: 0,
                                    offset: Offset(-2, 2),
                                  ),
                                  // Thicker outer stroke simulation
                                  Shadow(
                                    color: Colors.white,
                                    blurRadius: 2,
                                    offset: Offset(0, 0),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              if (memory.caption.isNotEmpty) ...[
                const SizedBox(height: 16),
                // Caption
                Text(
                  memory.caption,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              // Date
              Text(
                DateFormat.yMMMd().format(memory.date),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  GestureLongPressCallback _showDeleteDialog(BuildContext context) {
    return () {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Delete Memory?"),
          content: const Text("This cannot be undone."),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                onDelete();
                Navigator.pop(context);
              },
              child: const Text("Delete", style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );
    };
  }

  String _getEmoji(int index) {
    const emojis = ['♥️', '🤍', '🌸', '🤣', '🙊', '✨', '🫂', '🥺', '☹️'];
    if (index < 0 || index >= emojis.length) return emojis[0];
    return emojis[index];
  }
}
