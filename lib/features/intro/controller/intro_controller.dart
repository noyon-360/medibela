import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/intro_page.dart';

/// The intro carousel's current page.
///
/// `.autoDispose`: screen state, thrown away when the intro is replaced.
/// The state is a single value (the page), so no State class is needed
/// (like `themeModeProvider`).
///
///   ref.watch(introProvider)                           // dots + button label
///   ref.read(introProvider.notifier).setPage(i)        // on swipe
///
/// The screen owns the `PageController` (it's a UI object) and reports
/// every settled page here; navigation stays in the screen.
final introProvider = NotifierProvider.autoDispose<IntroController, IntroPage>(
  IntroController.new,
);

class IntroController extends Notifier<IntroPage> {
  @override
  IntroPage build() => IntroPage.values.first;

  /// Called from `PageView.onPageChanged`. Out-of-range values are ignored.
  void setPage(int index) {
    if (index < 0 || index >= IntroPage.values.length) return;
    state = IntroPage.values[index];
  }
}
