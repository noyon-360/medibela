import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/providers/app_initializer.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'core/utils/navigation.dart';
import 'features/splash/screens/splash_screen.dart';

Future<void> main() async {
  final container = await AppInitializer.initializeApp();

  runApp(UncontrolledProviderScope(container: container, child: const MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'MediBela',
      navigatorKey: AppNav.key,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.of(mode),
      home: const SplashScreen(),
    );
  }
}
