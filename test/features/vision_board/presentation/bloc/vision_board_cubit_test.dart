import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:my2026/features/vision_board/domain/repositories/vision_board_repository.dart';
import 'package:my2026/features/vision_board/presentation/bloc/vision_board_cubit.dart';
import 'package:my2026/features/vision_board/presentation/bloc/vision_board_state.dart';
import 'package:my2026/features/vision_board/domain/entities/vision_item.dart';
import 'package:dartz/dartz.dart';

class MockVisionBoardRepository extends Mock implements VisionBoardRepository {}

void main() {
  late VisionBoardCubit visionBoardCubit;
  late MockVisionBoardRepository mockVisionBoardRepository;

  setUp(() {
    mockVisionBoardRepository = MockVisionBoardRepository();
    visionBoardCubit = VisionBoardCubit(mockVisionBoardRepository);
    registerFallbackValue(VisionItem(id: '0', imagePath: '', x: 0, y: 0));
  });

  tearDown(() {
    visionBoardCubit.close();
  });

  group('VisionBoardCubit', () {
    final tItem = VisionItem(
      id: '1',
      imagePath: 'path/to/image',
      x: 0,
      y: 0,
      scale: 1.0,
      rotation: 0.0,
    );
    final tItems = [tItem];

    test('initial state is VisionBoardInitial', () {
      expect(visionBoardCubit.state, VisionBoardInitial());
    });

    blocTest<VisionBoardCubit, VisionBoardState>(
      'emits [VisionBoardLoading, VisionBoardLoaded] when loadItems is called successfully',
      build: () {
        when(
          () => mockVisionBoardRepository.getVisionItems(),
        ).thenAnswer((_) async => Right(tItems));
        return visionBoardCubit;
      },
      act: (cubit) => cubit.loadItems(),
      expect: () => [VisionBoardLoading(), VisionBoardLoaded(items: tItems)],
    );

    blocTest<VisionBoardCubit, VisionBoardState>(
      'emits [VisionBoardLoaded] when addItem is called',
      build: () {
        when(
          () => mockVisionBoardRepository.addVisionItem(any()),
        ).thenAnswer((_) async => const Right(null));
        when(
          () => mockVisionBoardRepository.getVisionItems(),
        ).thenAnswer((_) async => Right([tItem]));
        return visionBoardCubit;
      },
      seed: () => VisionBoardLoaded(items: []),
      act: (cubit) => cubit.addItem(tItem),
      expect: () => [
        VisionBoardLoaded(items: [tItem]),
      ],
    );
  });
}
