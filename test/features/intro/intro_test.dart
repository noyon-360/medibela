import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medibela/core/common/widgets/widgets.dart';
import 'package:medibela/core/constants/key_constants.dart';
import 'package:medibela/core/theme/app_colors.dart';
import 'package:medibela/core/theme/app_dimens.dart';
import 'package:medibela/core/theme/app_theme.dart';
import 'package:medibela/core/utils/l10n.dart';
import 'package:medibela/core/utils/navigation.dart';
import 'package:medibela/features/home/screens/home_screen.dart';
import 'package:medibela/features/intro/controller/intro_controller.dart';
import 'package:medibela/features/intro/models/intro_page.dart';
import 'package:medibela/features/intro/repo/intro_repo.dart';
import 'package:medibela/features/intro/screens/intro_screen.dart';
import 'package:medibela/features/intro/widgets/intro_hero.dart';
import 'package:medibela/features/language/controller/language_controller.dart';
import 'package:medibela/features/language/models/app_language.dart';
import 'package:medibela/features/onboarding/screens/user_type_screen.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  /// What [IntroRepo] saved, decoded (null = nothing saved).
  Future<Map<String, dynamic>?> savedSeen() async {
    final raw = await const FlutterSecureStorage().read(
      key: KeyConst.introSeen,
    );
    return raw == null ? null : jsonDecode(raw) as Map<String, dynamic>;
  }

  /// Every page seen in its current version.
  Map<String, int> allSeen() => {
    for (final p in IntroPage.values) p.id: p.version,
  };

  group('IntroPage ids and versions', () {
    test('ids are unique snake_case, versions start at 1', () {
      final ids = IntroPage.values.map((p) => p.id).toList();
      expect(ids.toSet(), hasLength(ids.length));
      for (final p in IntroPage.values) {
        expect(p.id, matches(RegExp(r'^[a-z][a-z0-9_]*$')));
        expect(p.version, greaterThanOrEqualTo(1));
        expect(IntroPage.fromId(p.id), p);
      }
      expect(IntroPage.fromId('nope'), isNull);
    });

    test('pending: unseen, new and changed pages, in order', () {
      expect(IntroPage.pending({}), IntroPage.values);
      expect(IntroPage.pending(allSeen()), isEmpty);

      // A page that was changed (version bumped) since it was seen.
      final changed = allSeen()..['scan'] = IntroPage.scan.version - 1;
      expect(IntroPage.pending(changed), [IntroPage.scan]);

      // A page added in a later app version (not in storage yet).
      final added = allSeen()..remove('family');
      expect(IntroPage.pending(added), [IntroPage.family]);
    });
  });

  group('IntroRepo', () {
    test('nothing saved → empty', () async {
      expect(await IntroRepo(const FlutterSecureStorage()).readSeen(), {});
    });

    test('markSeen saves id → version and merges', () async {
      final repo = IntroRepo(const FlutterSecureStorage());
      await repo.markSeen([IntroPage.reminders]);
      await repo.markSeen([IntroPage.family]);
      expect(await repo.readSeen(), {
        'reminders': IntroPage.reminders.version,
        'family': IntroPage.family.version,
      });
    });

    test('quick saves in a row are all kept', () async {
      final repo = IntroRepo(const FlutterSecureStorage());
      await Future.wait([
        for (final p in IntroPage.values) repo.markSeen([p]),
      ]);
      expect(await repo.readSeen(), allSeen());
    });

    test('drops removed pages and tampered values', () async {
      FlutterSecureStorage.setMockInitialValues({
        KeyConst.introSeen: jsonEncode({
          'reminders': 1,
          'old_page': 3, // removed from the app
          'scan': 'x',
          'family': -2,
        }),
      });
      final repo = IntroRepo(const FlutterSecureStorage());
      expect(await repo.readSeen(), {'reminders': 1});

      await repo.markSeen([IntroPage.scan]);
      expect(await savedSeen(), {
        'reminders': 1,
        'scan': IntroPage.scan.version,
      });
    });

    for (final raw in ['not json', '[1, 2]', '"text"', 'x' * 5000]) {
      test('broken value → empty (${raw.length} chars)', () async {
        FlutterSecureStorage.setMockInitialValues({KeyConst.introSeen: raw});
        expect(await IntroRepo(const FlutterSecureStorage()).readSeen(), {});
      });
    }

    test('removed by "Delete all my data", kept on logout', () {
      expect(KeyConst.settings, contains(KeyConst.introSeen));
      expect(KeyConst.all, contains(KeyConst.introSeen));
      expect(KeyConst.userData, isNot(contains(KeyConst.introSeen)));
    });
  });

  group('IntroController', () {
    ProviderContainer containerWith(Map<String, int> seen) {
      final container = ProviderContainer(
        overrides: [savedIntroSeenProvider.overrideWithValue(seen)],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('onboarding: every page; ignores out-of-range pages', () {
      final container = containerWith(allSeen());
      final provider = introProvider(IntroMode.onboarding);
      final sub = container.listen(provider, (_, _) {});
      addTearDown(sub.close);

      expect(sub.read().pages, IntroPage.values);
      expect(sub.read().current, IntroPage.reminders);
      container.read(provider.notifier).setPage(2);
      expect(sub.read().current, IntroPage.family);
      expect(sub.read().isLast, isFalse);
      container.read(provider.notifier).setPage(3);
      expect(sub.read().current, IntroPage.display);
      expect(sub.read().isLast, isTrue);
      container.read(provider.notifier).setPage(9);
      container.read(provider.notifier).setPage(-1);
      expect(sub.read().current, IntroPage.display);
    });

    test('update: only the new / changed pages', () {
      final container = containerWith(allSeen()..remove('scan'));
      final sub = container.listen(introProvider(IntroMode.update), (_, _) {});
      addTearDown(sub.close);
      expect(sub.read().pages, [IntroPage.scan]);
      expect(sub.read().isLast, isTrue);
    });

    test('saves each settled page; finish saves them all', () async {
      final container = containerWith({});
      final provider = introProvider(IntroMode.onboarding);
      final sub = container.listen(provider, (_, _) {});
      addTearDown(sub.close);
      await pumpEventQueue();
      expect(await savedSeen(), {'reminders': IntroPage.reminders.version});

      container.read(provider.notifier).setPage(1);
      await pumpEventQueue();
      expect((await savedSeen())!.keys, {'reminders', 'scan'});

      container.read(provider.notifier).finish();
      await pumpEventQueue();
      expect(await savedSeen(), allSeen());
    });
  });

  group('IntroScreen', () {
    Future<void> pumpScreen(
      WidgetTester tester, {
      AppThemeMode mode = AppThemeMode.standard,
      AppLanguage language = AppLanguage.english,
      double textScale = 1,
      bool reduceMotion = false,
      Size size = const Size(402, 874),
      IntroMode introMode = IntroMode.onboarding,
      Map<String, int> seen = const {},
    }) async {
      // Storage matches the start-up snapshot, as after AppInitializer.
      if (seen.isNotEmpty) {
        FlutterSecureStorage.setMockInitialValues({
          KeyConst.introSeen: jsonEncode(seen),
        });
      }
      tester.view.physicalSize = size * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            savedLanguageProvider.overrideWithValue(language),
            savedIntroSeenProvider.overrideWithValue(seen),
          ],
          child: MaterialApp(
            navigatorKey: AppNav.key,
            locale: language.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: AppTheme.of(mode, script: language.script),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(textScale),
                disableAnimations: reduceMotion,
              ),
              child: child!,
            ),
            home: IntroScreen(mode: introMode),
          ),
        ),
      );
      await tester.pump();
    }

    /// The picture animations loop forever, so `pumpAndSettle` would never
    /// return: pump long enough for a page slide (300 ms) instead.
    Future<void> settlePage(WidgetTester tester) async {
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    IntroPage currentPage(WidgetTester tester) =>
        ProviderScope.containerOf(tester.element(find.byType(IntroScreen)))
            .read(introProvider(IntroMode.onboarding))
            .current;

    Future<void> pumpNavigation(WidgetTester tester) async {
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    testWidgets('page 1 shows the Figma content and sizes', (tester) async {
      await pumpScreen(tester);

      expect(find.text('Skip'), findsOneWidget);
      expect(find.text('Never miss a dose'), findsOneWidget);
      expect(
        find.text(
          'Gentle reminders for every medicine, with a clear alarm you can '
          'trust.',
        ),
        findsOneWidget,
      );
      expect(find.text('Next'), findsOneWidget);

      final hero = tester.getRect(find.byType(IntroHero).first);
      expect(hero.height, AppSizes.introHeroHeight);
      expect(hero.left, AppSpacing.screen);
      expect(hero.right, 402 - AppSpacing.screen);

      // Skip keeps a 44 pt tap target.
      final skip = tester.getSize(find.byType(AppLinkButton));
      expect(skip.height, greaterThanOrEqualTo(AppSizes.minTap));
      expect(skip.width, greaterThanOrEqualTo(AppSizes.minTap));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Next walks the pages, then Get started leaves', (
      tester,
    ) async {
      await pumpScreen(tester);

      await tester.tap(find.text('Next'));
      await settlePage(tester);
      expect(currentPage(tester), IntroPage.scan);
      expect(find.text('Scan the pack, see the medicine'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await settlePage(tester);
      expect(currentPage(tester), IntroPage.family);
      expect(find.text('Care that includes family'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await settlePage(tester);
      expect(currentPage(tester), IntroPage.display);
      expect(find.text('Easy to read, your way'), findsOneWidget);
      expect(find.text('Get started'), findsOneWidget);
      expect(find.text('Next'), findsNothing);

      await tester.tap(find.text('Get started'));
      // Cupertino push; the intro loops animations, so fixed pumps.
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byType(UserTypeScreen), findsOneWidget);
      expect(find.byType(IntroScreen), findsNothing);
    });

    testWidgets('swiping changes the page', (tester) async {
      await pumpScreen(tester);
      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
      await settlePage(tester);
      expect(currentPage(tester), IntroPage.scan);
    });

    testWidgets('Skip leaves from any page and marks every page seen', (
      tester,
    ) async {
      await pumpScreen(tester);
      await tester.tap(find.text('Skip'));
      await pumpNavigation(tester);
      expect(find.byType(UserTypeScreen), findsOneWidget);
      expect(await savedSeen(), allSeen());
    });

    testWidgets('update mode: only the changed page, then Home', (
      tester,
    ) async {
      final seen = allSeen()..['scan'] = 0; // scan changed since
      await pumpScreen(tester, introMode: IntroMode.update, seen: seen);

      expect(find.text('Scan the pack, see the medicine'), findsOneWidget);
      expect(find.text('Never miss a dose'), findsNothing);
      // One page: it is the last, and the dots say "1 of 1".
      expect(find.text('Get started'), findsOneWidget);
      final dots = tester.widget<AppPageDots>(find.byType(AppPageDots));
      expect((dots.count, dots.index), (1, 0));

      await tester.tap(find.text('Get started'));
      await pumpNavigation(tester);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(UserTypeScreen), findsNothing);
      expect(await savedSeen(), allSeen());
    });

    testWidgets('update mode: Skip also goes Home', (tester) async {
      await pumpScreen(
        tester,
        introMode: IntroMode.update,
        seen: {'reminders': IntroPage.reminders.version},
      );
      expect(find.text('Next'), findsOneWidget); // scan, family, display
      await tester.tap(find.text('Skip'));
      await pumpNavigation(tester);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(await savedSeen(), allSeen());
    });

    testWidgets('Reduce motion: Next jumps without a slide', (tester) async {
      await pumpScreen(tester, reduceMotion: true);
      await tester.tap(find.text('Next'));
      await tester.pump();
      expect(currentPage(tester), IntroPage.scan);
      // Already on page 2 after one frame: no slide in between.
      final pages = tester.widget<PageView>(find.byType(PageView)).controller!;
      expect(pages.page, 1);
    });

    testWidgets('Arabic: translated, right-to-left, swipe mirrored', (
      tester,
    ) async {
      await pumpScreen(tester, language: AppLanguage.arabic);

      final title = find.text('لا تفوّت أي جرعة');
      expect(title, findsOneWidget);
      expect(Directionality.of(tester.element(title)), TextDirection.rtl);
      expect(tester.getTopRight(title).dx, closeTo(382, 0.5));
      // Skip sits on the left in RTL.
      expect(tester.getCenter(find.text('تخطَّ')).dx, lessThan(201));

      // In RTL the next page comes from the left.
      await tester.fling(find.byType(PageView), const Offset(300, 0), 1000);
      await settlePage(tester);
      expect(currentPage(tester), IntroPage.scan);
    });

    testWidgets('small phone: the picture card shrinks', (tester) async {
      await pumpScreen(tester, size: const Size(320, 568));
      final hero = tester.getRect(find.byType(IntroHero).first);
      expect(hero.height, lessThan(AppSizes.introHeroHeight));
      expect(hero.height, greaterThanOrEqualTo(AppSizes.introHeroMinHeight));
      expect(tester.takeException(), isNull);
    });

    group('picture animation (Figma 112:168)', () {
      const reminder = '8:00 AM · Take Paracetamol';
      const scanResult = 'Paracetamol 500 mg';

      /// Opacity of the floating card with [text].
      double cardOpacity(WidgetTester tester, String text) => tester
          .widget<FadeTransition>(
            find
                .ancestor(
                  of: find.text(text),
                  matching: find.byType(FadeTransition),
                )
                .first,
          )
          .opacity
          .value;

      Duration ms(int v) => Duration(milliseconds: v);

      testWidgets('page 1: card springs up, holds, leaves; loops seamlessly', (
        tester,
      ) async {
        const loop = 4200;
        await pumpScreen(tester);
        await tester.pump(); // ticker starts at 0 s

        // Start = Figma frame 1: no card yet.
        expect(cardOpacity(tester, reminder), 0);

        // 1.3 s: card up (spring done).
        await tester.pump(ms(1300));
        expect(cardOpacity(tester, reminder), closeTo(1, 0.01));

        // 3.0 s: still holding.
        await tester.pump(ms(1700));
        expect(cardOpacity(tester, reminder), closeTo(1, 0.01));

        // Just before the loop ends the card has almost gone, so the
        // restart (frame 1, no card) has no visible jump.
        await tester.pump(ms(loop - 3000 - 20));
        expect(cardOpacity(tester, reminder), lessThan(0.05));
        await tester.pump(ms(40)); // wraps into the next loop
        expect(cardOpacity(tester, reminder), lessThan(0.05));

        // Next loop: the card comes back.
        await tester.pump(ms(1300));
        expect(cardOpacity(tester, reminder), closeTo(1, 0.01));

        // Many loops later: still on page 1 (never auto-advances).
        await tester.pump(ms(loop * 5));
        expect(currentPage(tester), IntroPage.reminders);
        expect(tester.takeException(), isNull);
      });

      testWidgets('page 2 plays when reached, page 1 restarts on swipe back', (
        tester,
      ) async {
        await pumpScreen(tester);
        await tester.pump(ms(1500));

        await tester.tap(find.text('Next'));
        // The page changes mid-slide; scan starts then (≈ 0.1–0.5 s in).
        await settlePage(tester);
        await tester.pump(ms(800)); // still scanning
        expect(cardOpacity(tester, scanResult), 0);
        await tester.pump(ms(1000)); // ≈ 2.3 s: found, card up
        expect(cardOpacity(tester, scanResult), closeTo(1, 0.01));

        await tester.fling(find.byType(PageView), const Offset(300, 0), 1000);
        // Pump until the page flips back, then page 1 starts from 0 s.
        for (
          var i = 0;
          i < 20 && currentPage(tester) != IntroPage.reminders;
          i++
        ) {
          await tester.pump(ms(16));
        }
        expect(currentPage(tester), IntroPage.reminders);
        await tester.pump();
        expect(cardOpacity(tester, reminder), lessThan(0.5));
        await tester.pump(ms(1300));
        expect(cardOpacity(tester, reminder), closeTo(1, 0.01));
      });

      testWidgets('Reduce motion: settled last frame, nothing moves', (
        tester,
      ) async {
        await pumpScreen(tester, reduceMotion: true);
        expect(cardOpacity(tester, reminder), closeTo(1, 0.01));
        // Nothing is animating: no frames are scheduled.
        expect(tester.binding.hasScheduledFrame, isFalse);

        await tester.tap(find.text('Next'));
        await tester.pump();
        expect(cardOpacity(tester, scanResult), closeTo(1, 0.01));
        // Once the button's tap ripple is over, nothing runs.
        await tester.pump(ms(1500));
        expect(tester.binding.hasScheduledFrame, isFalse);

        // Intro 3 frame 4: the link is fully drawn (70 on the canvas).
        await tester.tap(find.text('Next'));
        await tester.pump();
        expect(
          find.byWidgetPredicate((w) => w is SizedBox && w.width == 70),
          findsOneWidget,
        );
        expect(cardOpacity(tester, 'Amma took her dose'), closeTo(1, 0.01));
      });

      testWidgets('Arabic: picture text translated, people mirrored', (
        tester,
      ) async {
        await pumpScreen(
          tester,
          language: AppLanguage.arabic,
          reduceMotion: true,
        );
        await tester.tap(find.text('التالي'));
        await tester.pump();
        await tester.tap(find.text('التالي'));
        await tester.pump();
        // RTL: "You" on the right, the caregiver on the left.
        final you = tester.getCenter(find.text('أنت'));
        final caregiver = tester.getCenter(find.text('مقدّم الرعاية'));
        expect(you.dx, greaterThan(caregiver.dx));
        expect(find.text('أمّا تناولت جرعتها'), findsOneWidget);
      });

      group('page 4 (Easy to read)', () {
        Future<void> openPage4(WidgetTester tester) async {
          for (var i = 0; i < 3; i++) {
            await tester.tap(find.text('Next'));
            await settlePage(tester);
          }
          expect(currentPage(tester), IntroPage.display);
        }

        /// Opacity of the chip label [text] (its own cross-fade).
        double labelOpacity(WidgetTester tester, String text) =>
            cardOpacity(tester, text);

        /// The sample "Mark as taken" button, in sample-screen points
        /// (before the picture is scaled down).
        double buttonHeight(WidgetTester tester) => tester
            .widget<Container>(
              find
                  .ancestor(
                    of: find.text('Mark as taken'),
                    matching: find.byType(Container),
                  )
                  .first,
            )
            .constraints!
            .maxHeight;

        testWidgets('Standard → Elder → High contrast → Standard, seamless', (
          tester,
        ) async {
          await pumpScreen(tester);
          await openPage4(tester);
          await tester.pump(); // loop starts at 0 s

          // 0.8 s: Standard.
          await tester.pump(ms(800));
          expect(labelOpacity(tester, 'Standard'), closeTo(1, 0.01));
          expect(labelOpacity(tester, 'Bigger text'), 0);
          expect(buttonHeight(tester), AppSizes.buttonHeight);

          // 2.6 s: Elder, real Elder button height.
          await tester.pump(ms(1800));
          expect(labelOpacity(tester, 'Bigger text'), closeTo(1, 0.01));
          expect(labelOpacity(tester, 'Standard'), 0);
          expect(buttonHeight(tester), AppSizes.buttonHeightElder);

          // 4.6 s: High contrast, Standard sizes again.
          await tester.pump(ms(2000));
          expect(labelOpacity(tester, 'High contrast'), closeTo(1, 0.01));
          expect(labelOpacity(tester, 'Bigger text'), 0);
          expect(buttonHeight(tester), AppSizes.buttonHeight);

          // Just past the 6 s restart: Standard again (no jump).
          await tester.pump(ms(1500));
          expect(labelOpacity(tester, 'Standard'), closeTo(1, 0.01));
          expect(tester.takeException(), isNull);
        });

        testWidgets("never changes the app's theme", (tester) async {
          await pumpScreen(tester);
          await openPage4(tester);
          await tester.pump(ms(2600)); // Elder look in the picture
          final page = tester.element(find.text('Easy to read, your way'));
          expect(Theme.of(page).extension<AppPalette>(), AppPalette.standard);
          expect(page.isElderMode, isFalse);
        });

        testWidgets('Reduce motion: the three looks stacked, still', (
          tester,
        ) async {
          await pumpScreen(tester, reduceMotion: true);
          for (var i = 0; i < 3; i++) {
            await tester.tap(find.text('Next'));
            await tester.pump();
          }
          expect(currentPage(tester), IntroPage.display);
          final standard = tester.getCenter(find.text('Standard'));
          final elder = tester.getCenter(find.text('Bigger text'));
          final contrast = tester.getCenter(find.text('High contrast'));
          // Stacked top to bottom, names lined up beside the previews.
          expect(standard.dy, lessThan(elder.dy));
          expect(elder.dy, lessThan(contrast.dy));
          final start = tester.getTopLeft(find.text('Standard')).dx;
          expect(tester.getTopLeft(find.text('Bigger text')).dx, start);
          expect(tester.getTopLeft(find.text('High contrast')).dx, start);
          expect(find.text('Mark as taken'), findsNWidgets(3));
          await tester.pump(ms(1500));
          expect(tester.binding.hasScheduledFrame, isFalse);
        });
      });
    });

    for (final mode in AppThemeMode.values) {
      for (final language in [
        AppLanguage.english,
        AppLanguage.bangla,
        AppLanguage.arabic,
      ]) {
        testWidgets(
          '${mode.name} · ${language.code} · large text: no overflow',
          (tester) async {
            await pumpScreen(
              tester,
              mode: mode,
              language: language,
              textScale: 2,
            );
            // Every page, on its last animation frame (the hold).
            for (final page in IntroPage.values) {
              await tester.pump();
              // Mid-hold: card up, idle motion running.
              await tester.pump(page.artLoop * 0.6);
              expect(tester.takeException(), isNull);
              await tester.fling(
                find.byType(PageView),
                Offset(language == AppLanguage.arabic ? 300 : -300, 0),
                1000,
              );
              await settlePage(tester);
            }
          },
        );
      }
    }
  });
}
