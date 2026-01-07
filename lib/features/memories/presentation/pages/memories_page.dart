import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/app_drawer.dart';
import '../../../../injection_container.dart';

import '../bloc/memories_cubit.dart';
import '../bloc/memories_state.dart';
import '../widgets/memory_card.dart';
import '../widgets/memories_empty_state.dart';
import '../widgets/add_memory_dialog.dart';
import '../../../../features/vision_board/presentation/pages/vision_board_page.dart';
import '../../../../core/ui/widgets/torn_paper_card.dart';
import '../../../../core/ui/widgets/scrapbook_loader.dart';

class MemoriesPage extends StatelessWidget {
  const MemoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MemoriesCubit>()..loadMemories(),
      child: const MemoriesView(),
    );
  }
}

class MemoriesView extends StatelessWidget {
  const MemoriesView({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const VisionBoardPage()),
        );
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: Colors.transparent,
        drawer: const AppDrawer(),
        body: Stack(
          children: [
            // 1. Background Image
            Positioned.fill(
              child: Image.asset(
                'assets/images/paper_bg.png',
                fit: BoxFit.cover,
              ),
            ),

            // 2. Custom Menu Button (Since AppBar is gone)
            Positioned(
              top: 40,
              left: 16,
              child: Builder(
                builder: (context) => IconButton(
                  icon: const Icon(Icons.menu, color: Colors.black87),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              ),
            ),

            // 3. Content
            SafeArea(
              child: BlocBuilder<MemoriesCubit, MemoriesState>(
                builder: (context, state) {
                  if (state is MemoriesLoading) {
                    return const Center(child: ScrapbookLoader());
                  } else if (state is MemoriesError) {
                    return Center(child: Text("Error: ${state.message}"));
                  } else if (state is MemoriesLoaded) {
                    if (state.memories.isEmpty) {
                      return const MemoriesEmptyState();
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.only(bottom: 100),
                      itemCount: state.memories.length,
                      itemBuilder: (context, index) {
                        final memory = state.memories[index];
                        return MemoryCard(
                          memory: memory,
                          onDelete: () {
                            context.read<MemoriesCubit>().deleteMemory(
                              memory.id,
                            );
                          },
                        );
                      },
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
        floatingActionButton: GestureDetector(
          onTap: () => _showAddMemoryDialog(context),
          child: TornPaperCard(
            color: AppTheme.charcoalColor,
            elevation: 6,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            margin: const EdgeInsets.only(bottom: 16, right: 8),
            child: Text(
              "Add Memory",
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16, // Small & Compact
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showAddMemoryDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<MemoriesCubit>(),
        child: const AddMemoryDialog(),
      ),
    );
  }
}
