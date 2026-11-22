import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:medibela/main.dart';

void main() {
  testWidgets('First launch: splash, then the Language screen', (
    WidgetTester tester,
  ) async {
    // Providers need a scope; tests use a fresh ProviderScope each time.
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.pump();
    expect(find.text('MediBela'), findsOneWidget);

    // Splash lasts 2 s, then a 300 ms fade.
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Choose your language'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
