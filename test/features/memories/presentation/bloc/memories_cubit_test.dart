import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:my2026/features/memories/domain/repositories/memories_repository.dart';
import 'package:my2026/features/memories/presentation/bloc/memories_cubit.dart';
import 'package:my2026/features/memories/presentation/bloc/memories_state.dart';
import 'package:my2026/features/memories/domain/entities/memory.dart';
import 'package:dartz/dartz.dart';

class MockMemoriesRepository extends Mock implements MemoriesRepository {}

void main() {
  late MemoriesCubit memoriesCubit;
  late MockMemoriesRepository mockMemoriesRepository;

  setUp(() {
    mockMemoriesRepository = MockMemoriesRepository();
    memoriesCubit = MemoriesCubit(mockMemoriesRepository);
    registerFallbackValue(
      Memory(id: '0', caption: 'Fallback', date: DateTime.now(), imagePath: ''),
    );
  });

  tearDown(() {
    memoriesCubit.close();
  });

  group('MemoriesCubit', () {
    final tMemory = Memory(
      id: '1',
      caption: 'Test Memory',
      date: DateTime.now(),
      imagePath: 'path/to/image',
    );
    final tMemories = [tMemory];

    test('initial state is MemoriesInitial', () {
      expect(memoriesCubit.state, MemoriesInitial());
    });

    blocTest<MemoriesCubit, MemoriesState>(
      'emits [MemoriesLoading, MemoriesLoaded] when loadMemories is called successfully',
      build: () {
        when(
          () => mockMemoriesRepository.getMemories(),
        ).thenAnswer((_) async => Right(tMemories));
        return memoriesCubit;
      },
      act: (cubit) => cubit.loadMemories(),
      expect: () => [MemoriesLoading(), MemoriesLoaded(tMemories)],
    );

    blocTest<MemoriesCubit, MemoriesState>(
      'emits [MemoriesLoaded] with new memory when addMemory is called',
      build: () {
        when(
          () => mockMemoriesRepository.addMemory(any()),
        ).thenAnswer((_) async => const Right(null));
        when(
          () => mockMemoriesRepository.getMemories(),
        ).thenAnswer((_) async => Right([tMemory]));
        return memoriesCubit;
      },
      seed: () => MemoriesLoaded([]),
      act: (cubit) => cubit.addMemory(tMemory),
      expect: () => [
        MemoriesLoaded([tMemory]),
      ],
    );

    blocTest<MemoriesCubit, MemoriesState>(
      'emits [MemoriesLoaded] with reduced list when deleteMemory is called',
      build: () {
        when(
          () => mockMemoriesRepository.deleteMemory(any()),
        ).thenAnswer((_) async => const Right(null));
        when(
          () => mockMemoriesRepository.getMemories(),
        ).thenAnswer((_) async => const Right([]));
        return memoriesCubit;
      },
      seed: () => MemoriesLoaded([tMemory]),
      act: (cubit) => cubit.deleteMemory(tMemory.id),
      expect: () => [MemoriesLoaded([])],
    );
  });
}
