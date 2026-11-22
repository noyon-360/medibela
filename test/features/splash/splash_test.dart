import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medibela/core/theme/app_theme.dart';
import 'package:medibela/core/utils/navigation.dart';
import 'package:medibela/features/splash/controller/splash_controller.dart';
import 'package:medibela/features/splash/screens/splash_screen.dart';

void main() {
  group('SplashController', () {
    // testWidgets gives fake time, so Future.delayed runs instantly on pump.
    testWidgets('goes through the 3 frames and finishes at 2 s', (
      tester,
    ) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final sub = container.listen(splashProvider, (_, _) {});
      addTearDown(sub.close);

      expect(sub.read().stage, SplashStage.hidden);

      await tester.pump(); // microtask → frame 2
      expect(sub.read().stage, SplashStage.brand);
      expect(sub.read().progress, 0.65);

      await tester.pump(SplashTiming.stage);
      expect(sub.read().stage, SplashStage.ready);
      expect(sub.read().progress, 1);
      expect(sub.read().next, isNull);

      await tester.pump(SplashTiming.stage + SplashTiming.readyHold);
      expect(sub.read().next, SplashNext.language);
    });

    testWidgets('waits for slow start-up work before frame 3', (tester) async {
      final work = Completer<void>();
      final container = ProviderContainer(
        overrides: [
          splashStartupStepsProvider.overrideWithValue([() => work.future]),
        ],
      );
      addTearDown(container.dispose);
      final sub = container.listen(splashProvider, (_, _) {});
      addTearDown(sub.close);

      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      expect(sub.read().stage, SplashStage.brand);

      work.complete();
      await tester.pump();
      expect(sub.read().stage, SplashStage.ready);

      // Let the hold timer finish so no timer is left pending.
      await tester.pump(SplashTiming.stage + SplashTiming.readyHold);
      expect(sub.read().next, SplashNext.language);
    });
  });

  group('SplashScreen', () {
    Future<void> pumpSplash(
      WidgetTester tester, {
      AppThemeMode mode = AppThemeMode.standard,
      bool reduceMotion = false,
      double textScale = 1,
    }) {
      return tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            navigatorKey: AppNav.key,
            theme: AppTheme.of(mode),
            home: MediaQuery(
              data: MediaQueryData(
                size: const Size(402, 874),
                disableAnimations: reduceMotion,
                textScaler: TextScaler.linear(textScale),
              ),
              child: const SplashScreen(),
            ),
          ),
        ),
      );
    }

    // Runs the splash to the end so no timers are left pending.
    Future<void> finish(WidgetTester tester) async {
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(seconds: 1));
    }

    for (final mode in AppThemeMode.values) {
      testWidgets('renders in ${mode.name} mode', (tester) async {
        await pumpSplash(tester, mode: mode);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 1500));

        expect(find.text('MediBela'), findsOneWidget);
        expect(
          find.text('Your medicines, on time. Your health, in one place.'),
          findsOneWidget,
        );
        expect(find.text('Getting things ready…'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await finish(tester);
      });
    }

    testWidgets('large text (2×) and reduce motion: no overflow', (
      tester,
    ) async {
      await pumpSplash(tester, reduceMotion: true, textScale: 2);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));

      final rotation = tester.widget<AnimatedRotation>(
        find.byType(AnimatedRotation),
      );
      expect(rotation.turns, 0);
      expect(tester.takeException(), isNull);
      await finish(tester);
    });

    testWidgets('lays out in RTL', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            navigatorKey: AppNav.key,
            theme: AppTheme.of(AppThemeMode.standard),
            home: const Directionality(
              textDirection: TextDirection.rtl,
              child: SplashScreen(),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1500));
      expect(tester.takeException(), isNull);
      await finish(tester);
    });

    testWidgets('replaces itself with the next screen when done', (
      tester,
    ) async {
      await pumpSplash(tester);
      await finish(tester);
      expect(find.byType(SplashScreen), findsNothing);
    });
  });
}
