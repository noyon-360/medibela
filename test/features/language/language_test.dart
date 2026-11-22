import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:medibela/core/constants/key_constants.dart';
import 'package:medibela/core/theme/app_text_styles.dart';
import 'package:medibela/core/theme/app_theme.dart';
import 'package:medibela/core/utils/l10n.dart';
import 'package:medibela/core/utils/navigation.dart';
import 'package:medibela/features/language/controller/language_controller.dart';
import 'package:medibela/features/language/models/app_language.dart';
import 'package:medibela/features/language/repo/language_repo.dart';
import 'package:medibela/features/language/screens/language_screen.dart';
import 'package:medibela/features/intro/screens/intro_screen.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  group('AppLanguage', () {
    test('six launch languages, names in their own script', () {
      expect(AppLanguage.values.map((l) => l.nativeName), [
        'English',
        'বাংলা',
        'العربية',
        'हिन्दी',
        'Español',
        'Français',
      ]);
      expect(AppLanguage.fallback, AppLanguage.english);
      expect(AppLanguage.arabic.isRtl, isTrue);
      expect(AppLanguage.bangla.isRtl, isFalse);
    });

    test('every language has a translation file', () {
      final codes = AppLocalizations.supportedLocales.map(
        (l) => l.languageCode,
      );
      expect(codes.toSet(), AppLanguage.values.map((l) => l.code).toSet());
    });

    test('fromCode ignores unknown or missing values', () {
      expect(AppLanguage.fromCode('bn'), AppLanguage.bangla);
      expect(AppLanguage.fromCode('xx'), isNull);
      expect(AppLanguage.fromCode('<script>'), isNull);
      expect(AppLanguage.fromCode(null), isNull);
    });

    test('search matches native, English, localised name and code', () {
      expect(AppLanguage.bangla.matches(''), isTrue);
      expect(AppLanguage.bangla.matches('বাং'), isTrue);
      expect(AppLanguage.bangla.matches('BAN'), isTrue);
      expect(AppLanguage.bangla.matches('beng', localized: 'Bengalí'), isTrue);
      expect(AppLanguage.french.matches('fr'), isTrue);
      expect(AppLanguage.french.matches('zzz'), isFalse);
    });
  });

  group('LanguageRepo', () {
    test('saves the code and reads it back', () async {
      const repo = LanguageRepo(FlutterSecureStorage());
      expect(await repo.read(), isNull);
      await repo.save(AppLanguage.hindi);
      expect(await repo.read(), AppLanguage.hindi);
      await repo.clear();
      expect(await repo.read(), isNull);
    });

    test('a tampered value counts as not chosen', () async {
      FlutterSecureStorage.setMockInitialValues({KeyConst.appLanguage: 'evil'});
      expect(await const LanguageRepo(FlutterSecureStorage()).read(), isNull);
    });
  });

  group('Controllers', () {
    test('defaults to English when nothing is saved', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(container.read(languageProvider), AppLanguage.english);
    });

    test('starts on the language saved at start-up', () {
      final container = ProviderContainer(
        overrides: [
          savedLanguageProvider.overrideWithValue(AppLanguage.arabic),
        ],
      );
      addTearDown(container.dispose);
      expect(container.read(languageProvider), AppLanguage.arabic);
    });

    test('picker: select, search, then confirm applies and saves', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final sub = container.listen(languagePickerProvider, (_, _) {});
      addTearDown(sub.close);
      final picker = container.read(languagePickerProvider.notifier);

      expect(sub.read().selected, AppLanguage.english);

      picker.select(AppLanguage.bangla);
      picker.search('ban');
      expect(sub.read().selected, AppLanguage.bangla);
      expect(sub.read().query, 'ban');
      // Highlighting alone doesn't change the app language.
      expect(container.read(languageProvider), AppLanguage.english);

      await picker.confirm();
      expect(container.read(languageProvider), AppLanguage.bangla);
      expect(
        await container.read(languageRepoProvider).read(),
        AppLanguage.bangla,
      );
      // Confirming must not reset the screen's state.
      expect(sub.read().query, 'ban');
    });

    test('search text is capped', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final sub = container.listen(languagePickerProvider, (_, _) {});
      addTearDown(sub.close);
      container.read(languagePickerProvider.notifier).search('a' * 500);
      expect(sub.read().query.length, 40);
    });
  });

  group('Typography rules', () {
    test('Latin languages keep the Figma styles', () {
      expect(AppTypography.of(AppScript.latin), AppTypography.latin);
      expect(AppTypography.latin.body, AppTextStyles.body);
    });

    test('Bangla / Hindi: +1 / +2 px, line height 1.6, no tracking', () {
      for (final script in [AppScript.bengali, AppScript.devanagari]) {
        final t = AppTypography.of(script);
        expect(t.body.fontSize, 18); // 16 + 2
        expect(t.caption.fontSize, 14); // 13 + 1
        expect(t.label.fontSize, 15); // 14 + 1
        expect(t.title.fontSize, 24); // 22 + 2
        expect(t.overline.letterSpacing, 0);
        for (final s in t.all) {
          expect(s.height, greaterThanOrEqualTo(1.6));
        }
      }
    });

    test('Bangla / Hindi in Elder mode: +3 px', () {
      final t = AppTypography.of(AppScript.bengali, elder: true);
      expect(t.elderBody.fontSize, 25); // 22 + 3
      expect(t.body.fontSize, 19);
    });

    test('Arabic: taller lines, Figma sizes, own font first', () {
      final t = AppTypography.of(AppScript.arabic);
      expect(t.body.fontSize, 16);
      expect(t.body.height, 1.6);
      expect(t.body.fontFamilyFallback!.first, AppFonts.arabic);
      expect(t.overline.letterSpacing, 0);
    });

    test('never italic, and every style falls back to the Noto fonts', () {
      for (final script in AppScript.values) {
        for (final elder in [false, true]) {
          for (final s in AppTypography.of(script, elder: elder).all) {
            expect(s.fontStyle, isNot(FontStyle.italic));
            expect(s.fontFamily, AppFonts.main);
            expect(
              s.fontFamilyFallback,
              containsAll([
                AppFonts.bengali,
                AppFonts.devanagari,
                AppFonts.arabic,
              ]),
            );
          }
        }
      }
    });
  });

  group('Digits', () {
    tearDown(AppDigits.useNativeDigits);

    test('0–9 by default, Bangla digits when asked', () async {
      await initializeDateFormatting('bn');
      final time = DateTime(2026, 1, 1, 8, 5);

      AppDigits.useNativeDigits();
      expect(NumberFormat.decimalPattern('bn').format(120), '120');
      expect(DateFormat.Hm('bn').format(time), '08:05');

      AppDigits.useNativeDigits(native: true);
      expect(NumberFormat.decimalPattern('bn').format(120), '১২০');
    });
  });

  group('LanguageScreen', () {
    Future<ProviderContainer> pumpScreen(
      WidgetTester tester, {
      AppThemeMode mode = AppThemeMode.standard,
      AppLanguage? saved,
      double textScale = 1,
    }) async {
      tester.view.physicalSize = const Size(1206, 2622); // 402 × 874 @3x
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [savedLanguageProvider.overrideWithValue(saved)],
          child: Consumer(
            builder: (context, ref, _) {
              final language = ref.watch(languageProvider);
              return MaterialApp(
                navigatorKey: AppNav.key,
                locale: language.locale,
                supportedLocales: AppLocalizations.supportedLocales,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                theme: AppTheme.of(mode, script: language.script),
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(textScale)),
                  child: child!,
                ),
                home: const LanguageScreen(),
              );
            },
          ),
        ),
      );
      await tester.pump();
      return ProviderScope.containerOf(
        tester.element(find.byType(LanguageScreen)),
      );
    }

    testWidgets('shows the Figma content with English selected', (
      tester,
    ) async {
      final container = await pumpScreen(tester);

      expect(find.text('Choose your language'), findsOneWidget);
      expect(
        find.text('You can change this anytime in Settings.'),
        findsOneWidget,
      );
      expect(find.text('Search language'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
      for (final l in AppLanguage.values) {
        expect(find.text(l.nativeName), findsWidgets);
      }
      expect(
        container.read(languagePickerProvider).selected,
        AppLanguage.english,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('a saved language is preselected (onboarding again)', (
      tester,
    ) async {
      final container = await pumpScreen(tester, saved: AppLanguage.bangla);
      expect(
        container.read(languagePickerProvider).selected,
        AppLanguage.bangla,
      );
    });

    testWidgets('tapping a row highlights it', (tester) async {
      final container = await pumpScreen(tester);
      await tester.tap(find.text('বাংলা'));
      await tester.pump();
      expect(
        container.read(languagePickerProvider).selected,
        AppLanguage.bangla,
      );
      // Only highlighted: the app stays in English until Continue.
      expect(container.read(languageProvider), AppLanguage.english);
    });

    testWidgets('search filters the list and shows the empty message', (
      tester,
    ) async {
      await pumpScreen(tester);

      await tester.enterText(find.byType(TextField), 'span');
      await tester.pump();
      expect(find.text('Español'), findsOneWidget);
      expect(find.text('Français'), findsNothing);

      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pump();
      expect(find.text('No language found'), findsOneWidget);
    });

    testWidgets('Continue saves Arabic and switches the app to RTL', (
      tester,
    ) async {
      final container = await pumpScreen(tester);
      await tester.tap(find.text('العربية'));
      await tester.pump();

      await tester.tap(find.text('Continue'));
      // Async button: loader waits 300 ms, stays ≥ 500 ms; then the push.
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(container.read(languageProvider), AppLanguage.arabic);
      expect(
        await container.read(languageRepoProvider).read(),
        AppLanguage.arabic,
      );
      final intro = tester.element(find.byType(IntroScreen));
      expect(Directionality.of(intro), TextDirection.rtl);
    });

    testWidgets('Bangla: translated, larger text, line height 1.6', (
      tester,
    ) async {
      await pumpScreen(tester, saved: AppLanguage.bangla);

      final title = tester.widget<Text>(find.text('আপনার ভাষা বেছে নিন'));
      expect(title.style!.fontSize, 24);
      expect(title.style!.height, 1.6);
      expect(find.text('চালিয়ে যান'), findsOneWidget);
      // Names stay in their own script; subtitles are in Bangla.
      expect(find.text('English'), findsOneWidget);
      expect(find.text('ইংরেজি'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Arabic: translated and laid out right-to-left', (
      tester,
    ) async {
      await pumpScreen(tester, saved: AppLanguage.arabic);

      final title = find.text('اختر لغتك');
      expect(title, findsOneWidget);
      expect(Directionality.of(tester.element(title)), TextDirection.rtl);
      // Title starts at the right margin (402 − 20).
      expect(tester.getTopRight(title).dx, closeTo(382, 0.5));
      expect(tester.takeException(), isNull);
    });

    for (final mode in AppThemeMode.values) {
      for (final language in [AppLanguage.english, AppLanguage.bangla]) {
        testWidgets(
          '${mode.name} · ${language.code} · large text: no overflow',
          (tester) async {
            await pumpScreen(tester, mode: mode, saved: language, textScale: 2);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  });
}
