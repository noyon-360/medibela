import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/common/widgets/widgets.dart';
import '../../../core/theme/app_colors.dart';
import '../../account/screens/account_tab_screen.dart';
import '../../home/screens/home_screen.dart';
import '../../medicines/screens/medicines_screen.dart';
import '../../orders/screens/orders_screen.dart';
import '../../store/screens/store_screen.dart';
import '../controller/bottom_nav_controller.dart';

/// App shell after onboarding: the five main tabs + [AppBottomNavBar].
///
/// Opened by the splash, the intro (update mode) and "8 Account".
///
/// Rebuilds are kept small:
/// - this widget watches nothing, so the Scaffold is built once;
/// - the nav bar and the tab body are separate [Consumer]s, each watching
///   only the field it needs (`.select`);
/// - tabs sit in an [IndexedStack]: built the first time they're opened,
///   then kept alive (scroll position, input and their own providers
///   survive a tab switch, so nothing reloads);
/// - hidden tabs get `TickerMode(enabled: false)` so their animations pause.
///
/// Detail screens are pushed with `AppNav` and cover the bar.
class BottomNavScreen extends ConsumerWidget {
  const BottomNavScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        // Back on another tab → Home; back on Home → leave the app.
        if (!ref.read(bottomNavProvider.notifier).backToHome()) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: context.colors.bgApp,
        body: const _TabsBody(),
        bottomNavigationBar: Consumer(
          builder: (context, ref, _) {
            final tab = ref.watch(bottomNavProvider.select((s) => s.tab));
            return AppBottomNavBar(
              currentIndex: tab.index,
              onTap: (i) => ref
                  .read(bottomNavProvider.notifier)
                  .select(BottomNavTab.values[i]),
            );
          },
        ),
      ),
    );
  }
}

class _TabsBody extends ConsumerWidget {
  const _TabsBody();

  /// const → Flutter skips rebuilding a tab when the stack rebuilds.
  static const _screens = <BottomNavTab, Widget>{
    BottomNavTab.home: HomeScreen(),
    BottomNavTab.medicines: MedicinesScreen(),
    BottomNavTab.store: StoreScreen(),
    BottomNavTab.orders: OrdersScreen(),
    BottomNavTab.account: AccountTabScreen(),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(bottomNavProvider.select((s) => s.tab));
    final visited = ref.watch(bottomNavProvider.select((s) => s.visited));

    return IndexedStack(
      index: tab.index,
      children: [
        for (final t in BottomNavTab.values)
          TickerMode(
            enabled: t == tab,
            child: visited.contains(t) ? _screens[t]! : const SizedBox.shrink(),
          ),
      ],
    );
  }
}
