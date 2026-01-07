import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/ui/app_drawer.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/vision_item.dart';
import '../bloc/vision_board_cubit.dart';
import '../bloc/vision_board_state.dart';
import '../widgets/vision_item_widget.dart';
import '../widgets/vision_board_delete_zone.dart';
import '../widgets/vision_board_menu_button.dart';

class VisionBoardPage extends StatelessWidget {
  const VisionBoardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<VisionBoardCubit>()..loadItems(),
      child: const VisionBoardView(),
    );
  }
}

class VisionBoardView extends StatefulWidget {
  const VisionBoardView({super.key});

  @override
  State<VisionBoardView> createState() => _VisionBoardViewState();
}

class _VisionBoardViewState extends State<VisionBoardView> {
  final ImagePicker _picker = ImagePicker();
  bool _isDragging = false;
  bool _isInDeleteZone = false;
  DateTime? _lastPressedAt;

  Future<void> _pickImage(Offset position) async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final bytes = await image.readAsBytes();
      final decodedImage = await decodeImageFromList(bytes);
      final aspectRatio = decodedImage.width / decodedImage.height;

      final double width = 150.0;
      final double height = width / aspectRatio;

      final newItem = VisionItem(
        id: const Uuid().v4(),
        imagePath: image.path,
        x: position.dx - (width / 2),
        y: position.dy - (height / 2),
        aspectRatio: aspectRatio,
      );
      if (mounted) {
        context.read<VisionBoardCubit>().addItem(newItem);
      }
    }
  }

  void _updateItemPosition(
    VisionItem item,
    Offset newPosition,
    Size containerSize,
  ) {
    final double width = 150 * item.scale;
    final double ratio = item.aspectRatio <= 0 ? 1.0 : item.aspectRatio;
    final double height = width / ratio;

    const double minVisible = 60.0;

    double clampedX = newPosition.dx;
    double clampedY = newPosition.dy;

    if (clampedX + width < minVisible) {
      clampedX = minVisible - width;
    } else if (clampedX > containerSize.width - minVisible) {
      clampedX = containerSize.width - minVisible;
    }

    if (clampedY + height < minVisible) {
      clampedY = minVisible - height;
    } else if (clampedY > containerSize.height - minVisible) {
      clampedY = containerSize.height - minVisible;
    }

    final updatedItem = item.copyWith(x: clampedX, y: clampedY);
    context.read<VisionBoardCubit>().updateItem(updatedItem);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final now = DateTime.now();
        if (_lastPressedAt == null ||
            now.difference(_lastPressedAt!) > const Duration(seconds: 2)) {
          _lastPressedAt = now;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Press back again to exit"),
              duration: Duration(seconds: 2),
            ),
          );
          return;
        }
        SystemNavigator.pop();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            // 1. Background
            Positioned.fill(
              child: Image.asset(
                'assets/images/paper_bg.png',
                fit: BoxFit.cover,
              ),
            ),

            // 2. Background Tap Detector
            Positioned.fill(
              child: GestureDetector(
                onLongPressStart: (details) {
                  _pickImage(details.localPosition);
                },
                behavior: HitTestBehavior.translucent,
              ),
            ),

            // 3. Vision Items
            BlocBuilder<VisionBoardCubit, VisionBoardState>(
              builder: (context, state) {
                if (state is VisionBoardLoaded) {
                  return Stack(
                    children: state.items.map((item) {
                      return Positioned(
                        left: item.x,
                        top: item.y,
                        child: VisionItemWidget(
                          item: item,
                          onUpdate: (updated) {
                            context.read<VisionBoardCubit>().updateItem(
                              updated,
                            );
                          },
                          onDoubleTap: () {
                            context.read<VisionBoardCubit>().bringToFront(item);
                          },
                          onDragStart: () => setState(() => _isDragging = true),
                          onDragEnd: (details) {
                            if (!_isInDeleteZone) {
                              final RenderBox box =
                                  context.findRenderObject() as RenderBox;
                              final localPosition = box.globalToLocal(
                                details.offset,
                              );
                              _updateItemPosition(
                                item,
                                localPosition,
                                box.size,
                              );
                            }

                            setState(() {
                              _isDragging = false;
                              _isInDeleteZone = false;
                            });
                          },
                        ),
                      );
                    }).toList(),
                  );
                }
                return const SizedBox.shrink();
              },
            ),

            // 4. Delete Zone
            VisionBoardDeleteZone(
              isVisible: _isDragging,
              onHover: (isInZone) {
                setState(() => _isInDeleteZone = isInZone);
              },
            ),

            // 5. Menu Button
            const VisionBoardMenuButton(),
          ],
        ),
        drawer: const AppDrawer(),
      ),
    );
  }
}
