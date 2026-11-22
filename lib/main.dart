import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/providers/app_initializer.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'core/utils/l10n.dart';
import 'core/utils/navigation.dart';
import 'features/language/controller/language_controller.dart';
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
    final language = ref.watch(languageProvider);

    return MaterialApp(
      title: 'MediBela',
      navigatorKey: AppNav.key,
      debugShowCheckedModeBanner: false,
      // The app language, not the phone's: the user picks it on the
      // Language screen. Arabic switches the whole app to right-to-left.
      locale: language.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.of(mode, script: language.script),
      home: const SplashScreen(),
    );
  }
}
