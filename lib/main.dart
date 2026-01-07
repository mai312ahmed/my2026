import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my2026/core/theme/app_theme.dart';
import 'package:my2026/injection_container.dart' as di;
import 'core/bloc/app_bloc_observer.dart';
import 'features/splash/presentation/splash_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  Bloc.observer = AppBlocObserver();

  await di.init();

  runApp(const My2026App());
}

class My2026App extends StatelessWidget {
  const My2026App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My 2026',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashPage(),
    );
  }
}
