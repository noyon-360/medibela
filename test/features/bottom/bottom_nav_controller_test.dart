import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medibela/features/bottom/controller/bottom_nav_controller.dart';

void main() {
  late ProviderContainer container;
  late BottomNavController nav;

  BottomNavState read() => container.read(bottomNavProvider);

  setUp(() {
    container = ProviderContainer();
    // Keep the autoDispose provider alive for the whole test.
    container.listen(bottomNavProvider, (_, _) {});
    nav = container.read(bottomNavProvider.notifier);
  });
  tearDown(() => container.dispose());

  test('starts on Home with only Home built', () {
    expect(read(), const BottomNavState());
    expect(read().visited, {BottomNavTab.home});
  });

  test('select switches tab and remembers visited tabs', () {
    nav.select(BottomNavTab.store);
    nav.select(BottomNavTab.orders);
    nav.select(BottomNavTab.store);
    expect(read().tab, BottomNavTab.store);
    expect(read().visited, {
      BottomNavTab.home,
      BottomNavTab.store,
      BottomNavTab.orders,
    });
  });

  test('selecting the current tab does not notify', () {
    var calls = 0;
    container.listen(bottomNavProvider, (_, _) => calls++);
    nav.select(BottomNavTab.home);
    expect(calls, 0);
  });

  test('backToHome goes Home first, then lets the app close', () {
    nav.select(BottomNavTab.account);
    expect(nav.backToHome(), isTrue);
    expect(read().tab, BottomNavTab.home);
    expect(nav.backToHome(), isFalse);
  });
}
