import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/intro_page.dart';
import '../repo/intro_repo.dart';

/// The intro pages seen on this device (page id → version), read by
/// `AppInitializer` before the first frame and passed in with an override
/// (like `savedOnboardingDoneProvider`). The splash uses it to decide
/// whether a finished user must see new / changed pages
/// ([IntroPage.pending]).
///
/// It is the value at start-up only; saves made later go to [IntroRepo]
/// and don't change it, so the page list stays fixed while the app runs.
/// App-wide, so not autoDispose.
final savedIntroSeenProvider = Provider<Map<String, int>>((ref) => const {});

/// The intro carousel: which pages it shows and the settled page.
///
/// `.autoDispose`: screen state, thrown away when the intro is replaced.
/// `.family` on [IntroMode]: the page list depends on why the intro is
/// open (every page in onboarding, only new / changed ones after an
/// update).
///
///   ref.watch(introProvider(mode).select((s) => s.isLast))  // button label
///   ref.listen(introProvider(mode).select((s) => s.current), …) // art loop
///   ref.read(introProvider(mode).notifier).setPage(i)       // on swipe
///   ref.read(introProvider(mode).notifier).finish()         // Skip / Get started
///
/// Every page is saved as seen once it has settled on screen; Skip and
/// Get started save every page of the carousel. Navigation stays in the
/// screen.
final introProvider = NotifierProvider.autoDispose
    .family<IntroController, IntroState, IntroMode>(IntroController.new);

@immutable
class IntroState {
  const IntroState({required this.pages, this.index = 0});

  /// The pages shown, in order. Never empty.
  final List<IntroPage> pages;

  /// Position in [pages] (not [IntroPage.index]).
  final int index;

  IntroPage get current => pages[index];

  bool get isLast => index == pages.length - 1;

  IntroState copyWith({int? index}) =>
      IntroState(pages: pages, index: index ?? this.index);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IntroState &&
          other.index == index &&
          listEquals(other.pages, pages);

  @override
  int get hashCode => Object.hash(index, Object.hashAll(pages));
}

class IntroController extends Notifier<IntroState> {
  IntroController(this.mode);

  final IntroMode mode;

  /// Read once: saves must still finish after the screen (and this
  /// controller) is gone, e.g. Skip saves and navigates at once.
  late final IntroRepo _repo;

  @override
  IntroState build() {
    _repo = ref.read(introRepoProvider);
    final pages = switch (mode) {
      IntroMode.onboarding => IntroPage.values,
      IntroMode.update => IntroPage.pending(ref.read(savedIntroSeenProvider)),
    };
    // Update mode is only opened when something is pending; fall back to
    // every page so the screen is never empty.
    final state = IntroState(pages: pages.isEmpty ? IntroPage.values : pages);
    _save([state.current]); // page 1 is on screen as soon as it opens
    return state;
  }

  /// Called from `PageView.onPageChanged`. Out-of-range values are ignored.
  void setPage(int index) {
    if (index < 0 || index >= state.pages.length) return;
    state = state.copyWith(index: index);
    _save([state.current]);
  }

  /// Skip or Get started: every page of this carousel counts as seen.
  void finish() => _save(state.pages);

  /// Fire and forget. A failed save only means the page shows again on a
  /// later launch, so errors are ignored (and nothing is logged).
  void _save(List<IntroPage> pages) => _repo.markSeen(pages).ignore();
}
