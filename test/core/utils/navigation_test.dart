import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medibela/core/utils/navigation.dart';

void main() {
  const pageKey = Key('next');

  Future<void> pumpApp(
    WidgetTester tester, {
    TextDirection direction = TextDirection.ltr,
    bool reduceMotion = false,
  }) {
    return tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: const Size(400, 800),
          disableAnimations: reduceMotion,
        ),
        child: MaterialApp(
          navigatorKey: AppNav.key,
          builder: (_, child) =>
              Directionality(textDirection: direction, child: child!),
          home: const Scaffold(body: Text('home')),
        ),
      ),
    );
  }

  // Half way through the 300 ms slide: where is the new page's left edge?
  Future<double> midSlideLeft(WidgetTester tester) async {
    AppNav.to<void>(
      const Scaffold(key: pageKey, body: Text('next')),
      cupertino: false,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    final left = tester.getTopLeft(find.byKey(pageKey)).dx;
    await tester.pumpAndSettle();
    return left;
  }

  testWidgets('LTR: forward slide comes from the right', (tester) async {
    await pumpApp(tester);
    expect(await midSlideLeft(tester), greaterThan(0));
  });

  testWidgets('RTL: forward slide comes from the left', (tester) async {
    await pumpApp(tester, direction: TextDirection.rtl);
    expect(await midSlideLeft(tester), lessThan(0));
  });

  testWidgets('Reduce motion: the page appears at once', (tester) async {
    await pumpApp(tester, reduceMotion: true);
    AppNav.to<void>(const Scaffold(key: pageKey, body: Text('next')));
    await tester.pump();
    await tester.pump();
    expect(tester.getTopLeft(find.byKey(pageKey)).dx, 0);
    expect(find.text('home'), findsNothing);
  });

  testWidgets('off replaces, back pops', (tester) async {
    await pumpApp(tester);
    AppNav.to<void>(const Scaffold(body: Text('a')));
    await tester.pumpAndSettle();
    AppNav.off<void>(const Scaffold(body: Text('b')), transition: .fade);
    await tester.pumpAndSettle();
    expect(find.text('a'), findsNothing);

    AppNav.back();
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });
}
