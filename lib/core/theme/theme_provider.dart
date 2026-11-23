import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_theme.dart';
import 'theme_mode_repo.dart';

/// The colour mode saved on this device, read by `AppInitializer` before
/// the first frame and passed in with an override, so an Elder or High
/// contrast user never sees a Standard flash. Null = never chosen.
///
/// It is the value at start-up only; use [themeModeProvider] for the
/// current mode.
final savedThemeModeProvider = Provider<AppThemeMode?>((ref) => null);

/// The app's colour mode (Settings → Accessibility: Standard / Elder /
/// High contrast).
///
/// App-wide and long-lived, so NOT autoDispose. The state is a single enum,
/// so no separate State class is needed.
///
///   ref.watch(themeModeProvider)                       // read + rebuild
///   await ref.read(themeModeProvider.notifier).set(m)  // change + save
final themeModeProvider = NotifierProvider<ThemeModeController, AppThemeMode>(
  ThemeModeController.new,
);

class ThemeModeController extends Notifier<AppThemeMode> {
  @override
  AppThemeMode build() =>
      ref.read(savedThemeModeProvider) ?? AppThemeMode.standard;

  /// Switches the app to [mode] at once and saves it.
  ///
  /// If saving fails, the mode still applies for this session; the user
  /// just picks it again next launch.
  Future<void> set(AppThemeMode mode) async {
    if (mode == state) return;
    state = mode;
    try {
      await ref.read(themeModeRepoProvider).save(mode);
    } on Exception {
      // Nothing to log: not PII, and the fallback above is safe.
    }
  }
}
