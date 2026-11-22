import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/providers/app_initializer.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'features/widget_gallery/screens/widget_gallery_screen.dart';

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
      debugShowCheckedModeBanner: false,
      theme: AppTheme.of(mode),
      home: const WidgetGalleryScreen(),
    );
  }
}
