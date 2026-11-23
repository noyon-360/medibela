import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../intro/controller/intro_controller.dart';
import '../../intro/models/intro_page.dart';
import '../../onboarding/controller/onboarding_controller.dart';

/// Figma "Loading · Animation" → 6 · Splash loading:
/// "A thin progress bar fills while the app opens (local database,
/// language, alarms). Show for 2 s at most. After it ends, go to the
/// Language screen on first launch or to Home. 3 frames, 700 ms each,
/// ease out."
class SplashTiming {
  SplashTiming._();

  /// One frame → next frame (ease out).
  static const stage = Duration(milliseconds: 700);

  /// Frame 3 stays on screen this long before we leave, so the whole
  /// splash is 700 + 700 + 600 = 2 s when start-up work is fast.
  static const readyHold = Duration(milliseconds: 600);

  /// Cross-fade into the next screen.
  static const exitFade = Duration(milliseconds: 300);
}

/// The 3 Figma frames.
enum SplashStage {
  /// Frame 1 (86:209): everything hidden, pill turned −35°.
  hidden,

  /// Frame 2 (86:219): logo + "MediBela" in, bar 65 %, status text.
  brand,

  /// Frame 3 (86:229): tagline in, bar full.
  ready,
}

/// Where the splash goes when it's done.
enum SplashNext {
  /// Onboarding not finished: start it (again) from the Language screen.
  language,

  /// Onboarding finished, but this version has new / changed intro pages:
  /// show those (`IntroMode.update`), then Home.
  intro,

  home,
}

/// One piece of start-up work (open the local DB, load the language,
/// schedule alarms…). The splash waits for all of them before frame 3.
typedef StartupStep = Future<void> Function();

/// Start-up work shown by the splash bar. Empty for now.
/// Saved settings (language, colour mode, onboarding, intro pages) are
/// already read by `AppInitializer` before the first frame, so they are
/// not steps here.
/// TODO(startup): add the encrypted DB and alarm scheduling steps here as
/// those services arrive. Tests override this provider.
final splashStartupStepsProvider = Provider.autoDispose<List<StartupStep>>(
  (ref) => const [],
);

/// Splash state. `.autoDispose`: it runs once and is thrown away when the
/// splash is replaced by the next screen.
///
///   ref.watch(splashProvider.select((s) => s.stage));   // animations
///   ref.listen(splashProvider.select((s) => s.next), …); // navigation
final splashProvider =
    NotifierProvider.autoDispose<SplashController, SplashState>(
      SplashController.new,
    );

@immutable
class SplashState {
  const SplashState({
    this.stage = SplashStage.hidden,
    this.progress = 0.3,
    this.next,
  });

  final SplashStage stage;

  /// 0.0 – 1.0, the bar fill. Figma: 48 / 104 / 160 of 160 px.
  final double progress;

  /// Set once when the splash is finished; the screen navigates on it.
  final SplashNext? next;

  SplashState copyWith({
    SplashStage? stage,
    double? progress,
    SplashNext? next,
  }) {
    return SplashState(
      stage: stage ?? this.stage,
      progress: progress ?? this.progress,
      next: next ?? this.next,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SplashState &&
          other.stage == stage &&
          other.progress == progress &&
          other.next == next;

  @override
  int get hashCode => Object.hash(stage, progress, next);
}

class SplashController extends Notifier<SplashState> {
  @override
  SplashState build() {
    // Start after build returns (state can't be set inside build).
    Future.microtask(_run);
    return const SplashState();
  }

  Future<void> _run() async {
    if (!ref.mounted) return;
    final steps = ref.read(splashStartupStepsProvider);

    // Frame 1 → 2.
    state = state.copyWith(stage: SplashStage.brand, progress: 0.65);

    // Frame 2 → 3 when the work is done, but never before the 700 ms
    // animation has finished. Steps run in parallel.
    // TODO(startup): when real steps exist, catch failures here and show
    // the "9 · States → Error" screen instead of continuing.
    await Future.wait([
      for (final step in steps) step(),
      Future<void>.delayed(SplashTiming.stage),
    ]);
    if (!ref.mounted) return;
    state = state.copyWith(stage: SplashStage.ready, progress: 1);

    await Future<void>.delayed(SplashTiming.stage + SplashTiming.readyHold);
    if (!ref.mounted) return;
    state = state.copyWith(next: _nextScreen());
  }

  /// Onboarding not finished → the whole onboarding again from the
  /// Language screen (a saved language is preselected there, it doesn't
  /// skip the screen). Finished → the new / changed intro pages first if
  /// there are any, otherwise Home. Both values are read at start-up by
  /// AppInitializer from secure storage.
  SplashNext _nextScreen() {
    if (!ref.read(savedOnboardingDoneProvider)) return SplashNext.language;
    final pending = IntroPage.pending(ref.read(savedIntroSeenProvider));
    return pending.isEmpty ? SplashNext.home : SplashNext.intro;
  }
}
