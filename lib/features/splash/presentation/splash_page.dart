import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/torn_paper_clipper.dart';
import '../../../../injection_container.dart' as di;
import '../../../../core/services/notification_service.dart';

import '../../vision_board/presentation/pages/vision_board_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

    _startSplashSequence();
  }

  Future<void> _startSplashSequence() async {
    // Start Animation
    _controller.forward();

    // Initialize Notifications concurrently (doesn't block UI paint)
    try {
      final notificationService = di.sl<NotificationService>();
      await notificationService.requestPermissions();
      await notificationService.scheduleDailyNotification(hour: 20, minute: 0);
    } catch (e) {
      debugPrint("Error initializing notifications in splash: $e");
    }

    // Ensure we wait at least for the animation/delay
    await Future.delayed(
      const Duration(seconds: 8),
    ); // Reduced from 5 to feel snappier but allow init time

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const VisionBoardPage()),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor, // Warm Paper from Theme
      body: FadeTransition(
        opacity: _opacityAnimation,
        child: Stack(
          children: [
            // 1. Centered Logo
            Center(
              child: Image.asset(
                'assets/images/katkout.png',
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.fill,
              ),
            ),

            // 2. "Paper Scrap" Text Overlay
            Align(
              alignment: const Alignment(
                0,
                -0.65,
              ), // Moved to top half (empty space)
              child: FadeTransition(
                opacity: _opacityAnimation,
                child: Transform.rotate(
                  angle: -0.05, // ~3 degrees tilt
                  child: PhysicalShape(
                    color: Colors.white.withValues(
                      alpha: 0.9,
                    ), // Slightly transparent paper
                    elevation: 4,
                    shadowColor: Colors.black.withValues(alpha: 0.2),
                    clipper: TornPaperClipper(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 20,
                      ),
                      child: Text(
                        "هنحاول ونفشل\nونحاول ونفشل\nبس لازم نعرف انو\nمفيش فاشل بحاول\n♥️ أنت اشطر كتكوت ♥️",
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontSize: 28, // Bigger for impact
                          fontWeight: FontWeight.bold,
                          height: 1.4,
                          color: AppTheme.charcoalColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
