import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:medibela/main.dart';

void main() {
  testWidgets('App opens on the splash, then the widget gallery', (
    WidgetTester tester,
  ) async {
    // Providers need a scope; tests use a fresh ProviderScope each time.
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.pump();
    expect(find.text('MediBela'), findsOneWidget);

    // Splash lasts 2 s, then a 300 ms fade. The gallery has always-running
    // animations, so use fixed pumps instead of pumpAndSettle.
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Widget gallery'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
