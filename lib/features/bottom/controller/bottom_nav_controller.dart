import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The main tabs, in bottom-bar order (Figma "Bottom nav").
enum BottomNavTab { home, medicines, store, orders, account }

/// Which main tab is showing, and which tabs have been built so far.
///
/// autoDispose: it lives as long as `BottomNavScreen`. After logout
/// (`AppNav.offAll`) the next session starts on Home with no old tabs.
/// Screens on top of the shell can still switch tab while it's open:
///
///   ref.read(bottomNavProvider.notifier).select(BottomNavTab.orders);
final bottomNavProvider =
    NotifierProvider.autoDispose<BottomNavController, BottomNavState>(
      BottomNavController.new,
    );

@immutable
class BottomNavState {
  const BottomNavState({
    this.tab = BottomNavTab.home,
    this.visited = const {BottomNavTab.home},
  });

  /// The tab on screen.
  final BottomNavTab tab;

  /// Tabs opened at least once. Only these are built (lazy), and once
  /// built they stay alive, so they don't rebuild or reload data when the
  /// user comes back.
  final Set<BottomNavTab> visited;

  BottomNavState copyWith({BottomNavTab? tab, Set<BottomNavTab>? visited}) =>
      BottomNavState(tab: tab ?? this.tab, visited: visited ?? this.visited);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BottomNavState &&
          other.tab == tab &&
          setEquals(other.visited, visited);

  @override
  int get hashCode => Object.hash(tab, Object.hashAllUnordered(visited));
}

class BottomNavController extends Notifier<BottomNavState> {
  @override
  BottomNavState build() => const BottomNavState();

  /// Shows [tab] and marks it as built. Same tab → no state change, so
  /// nothing rebuilds.
  void select(BottomNavTab tab) {
    if (tab == state.tab) return;
    state = state.copyWith(
      tab: tab,
      visited: state.visited.contains(tab)
          ? state.visited
          : Set.unmodifiable({...state.visited, tab}),
    );
  }

  /// Android Back: go to Home first. Returns false when already on Home,
  /// so the screen lets the app close.
  bool backToHome() {
    if (state.tab == BottomNavTab.home) return false;
    select(BottomNavTab.home);
    return true;
  }
}
