import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_theme.dart';

/// The app's colour mode (Settings → Accessibility: Standard / Elder /
/// High contrast).
///
/// App-wide and long-lived, so NOT autoDispose. The state is a single enum,
/// so no separate State class is needed.
///
///   ref.watch(themeModeProvider)                       // read + rebuild
///   ref.read(themeModeProvider.notifier).set(mode)     // change
final themeModeProvider = NotifierProvider<ThemeModeController, AppThemeMode>(
  ThemeModeController.new,
);

class ThemeModeController extends Notifier<AppThemeMode> {
  @override
  AppThemeMode build() => AppThemeMode.standard;

  // TODO(storage): restore / persist the choice once local storage exists.
  void set(AppThemeMode mode) => state = mode;
}
