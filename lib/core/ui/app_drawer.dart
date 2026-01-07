import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../features/goals/presentation/pages/goals_page.dart';
import '../../features/planner/presentation/pages/planner_page.dart';
import '../../features/vision_board/presentation/pages/vision_board_page.dart';
import '../../features/memories/presentation/pages/memories_page.dart';
import '../theme/app_theme.dart';
import 'right_sided_torn_paper_clipper.dart';
import 'widgets/torn_paper_card.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.transparent,
      elevation: 0,
      width: 300,
      child: PhysicalShape(
        clipper: RightSidedTornPaperClipper(),
        color: AppTheme.warmPaperColor,
        elevation: 8,
        shadowColor: Colors.black.withValues(alpha: 0.4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Image.asset('assets/images/app_icon.png'),
            ),
            const SizedBox(height: 40),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildMenuItem(
                      context,
                      title: "Vision Board",
                      targetPage: const VisionBoardPage(),
                      isSelected: context.widget is VisionBoardPage,
                    ),
                    _buildMenuItem(
                      context,
                      title: "My Goals",
                      targetPage: const GoalsPage(),
                      isSelected: context.widget is GoalsPage,
                    ),
                    _buildMenuItem(
                      context,
                      title: "Planner",
                      targetPage: const PlannerPage(),
                      isSelected: context.widget is PlannerPage,
                    ),
                    _buildMenuItem(
                      context,
                      title: "My Memories",
                      targetPage: const MemoriesPage(),
                      isSelected: context.widget is MemoriesPage,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required String title,
    required Widget targetPage,
    required bool isSelected,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 20),
      child: TornPaperCard(
        onTap: () {
          if (!isSelected) {
            Navigator.pop(context);
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => targetPage),
            );
          } else {
            Navigator.pop(context);
          }
        },
        color: isSelected
            ? const Color(0xFFFDFBF7)
            : Colors.white.withValues(alpha: 0.7),
        elevation: 6,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        child: Container(
          width: double.infinity,
          color: isSelected ? Colors.yellow.withValues(alpha: 0.1) : null,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: GoogleFonts.caveat(
                  fontSize: 22, // Reduced size
                  fontWeight: FontWeight.bold,
                  color: isSelected ? AppTheme.primaryColor : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
