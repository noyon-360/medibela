import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:medibela/main.dart';

void main() {
  testWidgets('Widget gallery renders', (WidgetTester tester) async {
    // Providers need a scope; tests use a fresh ProviderScope each time.
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    // The gallery contains always-running animations, so use a fixed pump
    // instead of pumpAndSettle.
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Widget gallery'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
