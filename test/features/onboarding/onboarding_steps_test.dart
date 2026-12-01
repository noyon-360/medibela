import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medibela/core/common/widgets/widgets.dart';
import 'package:medibela/core/constants/key_constants.dart';
import 'package:medibela/core/providers/core_provider.dart';
import 'package:medibela/core/services/permission_service.dart';
import 'package:medibela/core/services/tts_service.dart';
import 'package:medibela/core/theme/app_dimens.dart';
import 'package:medibela/core/theme/app_theme.dart';
import 'package:medibela/core/utils/l10n.dart';
import 'package:medibela/core/utils/navigation.dart';
import 'package:medibela/features/account/controller/user_name_controller.dart';
import 'package:medibela/features/account/repo/profile_repo.dart';
import 'package:medibela/features/home/screens/home_screen.dart';
import 'package:medibela/features/language/controller/language_controller.dart';
import 'package:medibela/features/language/models/app_language.dart';
import 'package:medibela/features/onboarding/controller/account_controller.dart';
import 'package:medibela/features/onboarding/controller/assistant_controller.dart';
import 'package:medibela/features/onboarding/controller/permissions_controller.dart';
import 'package:medibela/features/onboarding/controller/user_type_controller.dart';
import 'package:medibela/features/onboarding/models/user_type.dart';
import 'package:medibela/features/onboarding/repo/auth_repo.dart';
import 'package:medibela/features/onboarding/screens/account_screen.dart';
import 'package:medibela/features/onboarding/screens/assistant_screen.dart';
import 'package:medibela/features/onboarding/screens/permissions_screen.dart';
import 'package:medibela/features/onboarding/screens/safety_note_screen.dart';
import 'package:medibela/features/onboarding/screens/user_name_screen.dart';
import 'package:medibela/features/onboarding/screens/user_type_screen.dart';
import 'package:medibela/features/onboarding/widgets/user_type_card.dart';

/// A fake phone: [access] is what it allows now, [answers] what each
/// system prompt returns. Records prompts and Settings visits.
class FakePermissionService extends PermissionService {
  FakePermissionService({
    this.android = true,
    Map<AppPermission, PermissionAccess>? access,
  }) : access = {
         for (final p in AppPermission.values) p: PermissionAccess.notAsked,
         ...?access,
       };

  final bool android;
  final Map<AppPermission, PermissionAccess> access;
  final answers = <AppPermission, PermissionAccess>{};
  final requested = <AppPermission>[];
  var settingsOpened = 0;

  @override
  bool isSupported(AppPermission permission) =>
      permission != AppPermission.exactAlarms || android;

  @override
  Future<PermissionAccess> status(AppPermission permission) async =>
      access[permission]!;

  @override
  Future<PermissionAccess> request(AppPermission permission) async {
    requested.add(permission);
    return access[permission] = answers[permission] ?? PermissionAccess.allowed;
  }

  @override
  Future<bool> openSettings() async {
    settingsOpened++;
    return true;
  }
}

/// Records calls; succeeds or throws [error].
class FakeAuthRepo implements AuthRepo {
  FakeAuthRepo([this.error]);

  final Exception? error;
  final calls = <String>[];

  @override
  Future<void> createAccount({
    required String identifier,
    required String password,
  }) async {
    calls.add('create:$identifier');
    if (error != null) throw error!;
  }

  @override
  Future<void> signInWith(AuthMethod method) async {
    calls.add(method.name);
    if (error != null) throw error!;
  }
}

/// A fake speech engine: [languages] are the installed voices; [speak]
/// keeps "playing" until [finish] or [stop].
class FakeTtsService extends TtsService {
  FakeTtsService({this.languages = const {'en'}});

  final Set<String> languages;
  final spoken = <(String, String, TtsGender)>[];
  var stops = 0;
  Completer<void>? _playing;

  bool get isPlaying => _playing != null;

  @override
  Future<bool> hasVoiceFor(String languageCode) async =>
      languages.contains(languageCode);

  @override
  Future<void> speak(
    String text, {
    required String languageCode,
    required TtsGender gender,
  }) {
    finish();
    spoken.add((text, languageCode, gender));
    return (_playing = Completer<void>()).future;
  }

  @override
  Future<void> stop() async {
    stops++;
    finish();
  }

  /// The current sample ends.
  void finish() {
    final p = _playing;
    _playing = null;
    if (p != null && !p.isCompleted) p.complete();
  }
}

const _storage = FlutterSecureStorage();

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  // ===========================================================================
  // Controllers
  // ===========================================================================

  group('UserTypeController', () {
    test('starts on "For myself", Continue saves the code', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final sub = container.listen(userTypeProvider, (_, _) {});
      addTearDown(sub.close);

      expect(sub.read(), UserType.myself);
      container.read(userTypeProvider.notifier).select(UserType.caregiver);
      expect(sub.read(), UserType.caregiver);
      await container.read(userTypeProvider.notifier).confirm();
      expect(await _storage.read(key: KeyConst.userType), 'caregiver');
    });
  });

  group('NameValidator', () {
    test('any script; letters, marks, joiners and name punctuation', () {
      for (final name in [
        'Noyon',
        'Mary-Jane',
        "O'Neil",
        'Md. Rahim',
        'নয়ন',
        'র\u200D্যাব', // ZWJ kept (Bangla)
        'नयन',
        'محمد',
        'José',
      ]) {
        expect(NameValidator.check(name), isNull, reason: name);
      }
    });

    test('required, letters only, max length', () {
      expect(NameValidator.check(null), NameError.required);
      expect(NameValidator.check('   '), NameError.required);
      expect(NameValidator.check('--'), NameError.invalid);
      expect(NameValidator.check('<script>'), NameError.invalid);
      expect(NameValidator.check('Noyon1'), NameError.invalid);
      expect(NameValidator.check('a' * NameValidator.maxLength), isNull);
      expect(
        NameValidator.check('a' * (NameValidator.maxLength + 1)),
        NameError.invalid,
      );
    });

    test('clean: trims, merges spaces, drops controls and bidi overrides', () {
      expect(NameValidator.clean('  Noyon \n  Ahmed '), 'Noyon Ahmed');
      expect(NameValidator.clean('\u202ENoyon\u2066\u0000'), 'Noyon');
      expect(NameValidator.clean(null), '');
    });
  });

  group('ProfileRepo / UserNameController', () {
    test('saves the cleaned name; read checks it again', () async {
      const repo = ProfileRepo(_storage);
      expect(await repo.readName(), isNull);
      await repo.saveName('  Noyon  ');
      expect(await _storage.read(key: KeyConst.displayName), 'Noyon');
      expect(await repo.readName(), 'Noyon');

      // Tampered value → no name.
      await _storage.write(key: KeyConst.displayName, value: '<img src=x>');
      expect(await repo.readName(), isNull);
    });

    test('starts with the saved name; save and clear', () async {
      final container = ProviderContainer(
        overrides: [savedUserNameProvider.overrideWithValue('Aria')],
      );
      addTearDown(container.dispose);

      expect(container.read(userNameProvider), 'Aria');
      await container.read(userNameProvider.notifier).save(' Rohan ');
      expect(container.read(userNameProvider), 'Rohan');
      expect(await _storage.read(key: KeyConst.displayName), 'Rohan');

      await container.read(userNameProvider.notifier).clear();
      expect(container.read(userNameProvider), isNull);
      expect(await _storage.read(key: KeyConst.displayName), isNull);
    });
  });

  group('PermissionsController', () {
    ProviderContainer make(FakePermissionService service) {
      final container = ProviderContainer(
        overrides: [permissionServiceProvider.overrideWithValue(service)],
      );
      addTearDown(container.dispose);
      return container;
    }

    /// Builds the controller and waits for the first status read.
    Future<(ProviderContainer, ProviderSubscription<PermissionsState>)> load(
      FakePermissionService service,
    ) async {
      final container = make(service);
      final sub = container.listen(permissionsProvider, (_, _) {});
      addTearDown(sub.close);
      await pumpEventQueue();
      return (container, sub);
    }

    test('switches show what the phone allows; none on by default', () async {
      final (_, sub) = await load(
        FakePermissionService(
          access: {AppPermission.camera: PermissionAccess.allowed},
        ),
      );
      expect(sub.read().rows, AppPermission.values);
      expect(
        [
          for (final p in AppPermission.values)
            if (sub.read().isOn(p)) p,
        ],
        [AppPermission.camera],
      );
    });

    test('rows are disabled until the phone has answered', () {
      final container = make(FakePermissionService());
      final sub = container.listen(permissionsProvider, (_, _) {});
      addTearDown(sub.close);
      expect(sub.read().canToggle(AppPermission.notifications), isFalse);
    });

    test('iOS has no exact alarms row', () async {
      final service = FakePermissionService(android: false);
      final (container, sub) = await load(service);

      expect(sub.read().rows, isNot(contains(AppPermission.exactAlarms)));
      // A hidden row can't be switched on.
      expect(
        await container
            .read(permissionsProvider.notifier)
            .toggle(AppPermission.exactAlarms, true),
        PermissionToggle.ignored,
      );
      expect(service.requested, isEmpty);
    });

    test('on → system prompt; Allow turns it on, Deny leaves it off', () async {
      final service = FakePermissionService()
        ..answers[AppPermission.microphone] = PermissionAccess.notAsked;
      final (container, sub) = await load(service);
      final notifier = container.read(permissionsProvider.notifier);

      expect(
        await notifier.toggle(AppPermission.camera, true),
        PermissionToggle.done,
      );
      expect(sub.read().isOn(AppPermission.camera), isTrue);

      expect(
        await notifier.toggle(AppPermission.microphone, true),
        PermissionToggle.done,
      );
      expect(sub.read().isOn(AppPermission.microphone), isFalse);
      expect(service.requested, [
        AppPermission.camera,
        AppPermission.microphone,
      ]);
    });

    test('a row is busy while its prompt is open', () async {
      final (container, sub) = await load(FakePermissionService());
      final notifier = container.read(permissionsProvider.notifier);

      final first = notifier.toggle(AppPermission.camera, true);
      expect(sub.read().canToggle(AppPermission.camera), isFalse);
      expect(
        await notifier.toggle(AppPermission.camera, true),
        PermissionToggle.ignored,
      );
      await first;
      expect(sub.read().canToggle(AppPermission.camera), isTrue);
    });

    test('off on an allowed row → Settings, nothing asked', () async {
      final service = FakePermissionService(
        access: {AppPermission.notifications: PermissionAccess.allowed},
      );
      final (container, sub) = await load(service);
      final notifier = container.read(permissionsProvider.notifier);

      expect(
        await notifier.toggle(AppPermission.notifications, false),
        PermissionToggle.turnOffInSettings,
      );
      expect(sub.read().isOn(AppPermission.notifications), isTrue);
      expect(service.requested, isEmpty);

      await notifier.openSettings();
      expect(service.settingsOpened, 1);
    });

    test('on after "deny for good" → Settings, no prompt', () async {
      final service = FakePermissionService(
        access: {AppPermission.camera: PermissionAccess.blockedUntilSettings},
      );
      final (container, _) = await load(service);
      expect(
        await container
            .read(permissionsProvider.notifier)
            .toggle(AppPermission.camera, true),
        PermissionToggle.allowInSettings,
      );
      expect(service.requested, isEmpty);
    });

    test('restricted rows are disabled', () async {
      final (_, sub) = await load(
        FakePermissionService(
          access: {AppPermission.camera: PermissionAccess.restricted},
        ),
      );
      expect(sub.read().canToggle(AppPermission.camera), isFalse);
    });

    test('back from Settings: refresh reads the phone again', () async {
      final service = FakePermissionService();
      final (container, sub) = await load(service);
      expect(sub.read().isOn(AppPermission.camera), isFalse);

      service.access[AppPermission.camera] = PermissionAccess.allowed;
      await container.read(permissionsProvider.notifier).refresh();
      expect(sub.read().isOn(AppPermission.camera), isTrue);
    });
  });

  group('AssistantPickerController', () {
    (ProviderContainer, FakeTtsService) make({
      AppLanguage language = AppLanguage.english,
      Set<String> voices = const {'en'},
    }) {
      final tts = FakeTtsService(languages: voices);
      final container = ProviderContainer(
        overrides: [
          savedLanguageProvider.overrideWithValue(language),
          ttsServiceProvider.overrideWithValue(tts),
        ],
      );
      addTearDown(container.dispose);
      return (container, tts);
    }

    test(
      'Aria first; preview speaks, ends with the voice; Continue saves',
      () async {
        final (container, tts) = make();
        final sub = container.listen(assistantPickerProvider, (_, _) {});
        addTearDown(sub.close);
        final notifier = container.read(assistantPickerProvider.notifier);

        expect(sub.read().selected, AssistantVoice.female);
        notifier.select(AssistantVoice.male);
        unawaited(notifier.preview(AssistantVoice.female));
        await pumpEventQueue();
        expect(sub.read().selected, AssistantVoice.male);
        expect(sub.read().previewing, AssistantVoice.female);
        expect(tts.spoken.single, (
          "Hi, I'm Aria. It's 8 AM: time for your morning medicine.",
          'en',
          TtsGender.female,
        ));

        tts.finish();
        await pumpEventQueue();
        expect(sub.read().previewing, isNull);

        unawaited(notifier.preview(AssistantVoice.male));
        await pumpEventQueue();
        await notifier.confirm();
        expect(sub.read().previewing, isNull);
        expect(tts.isPlaying, isFalse);
        expect(await _storage.read(key: KeyConst.assistantVoice), 'male');
      },
    );

    test('same Preview again stops; the other one switches', () async {
      final (container, tts) = make();
      final sub = container.listen(assistantPickerProvider, (_, _) {});
      addTearDown(sub.close);
      final notifier = container.read(assistantPickerProvider.notifier);

      unawaited(notifier.preview(AssistantVoice.female));
      await pumpEventQueue();
      unawaited(notifier.preview(AssistantVoice.male));
      await pumpEventQueue();
      // Aria's sample was cut off, but Rohan's preview is still on.
      expect(sub.read().previewing, AssistantVoice.male);
      expect(tts.spoken.map((s) => s.$3), [TtsGender.female, TtsGender.male]);

      await notifier.preview(AssistantVoice.male);
      expect(sub.read().previewing, isNull);
      expect(tts.isPlaying, isFalse);
      expect(tts.stops, 1);
    });

    test('app language voice, or English when the phone has none', () async {
      final (bn, bnTts) = make(
        language: AppLanguage.bangla,
        voices: {'en', 'bn'},
      );
      unawaited(
        bn.read(assistantPickerProvider.notifier).preview(AssistantVoice.male),
      );
      await pumpEventQueue();
      expect(bnTts.spoken.single.$2, 'bn');
      expect(bnTts.spoken.single.$1, contains('রোহান'));

      final (noBn, noBnTts) = make(language: AppLanguage.bangla);
      unawaited(
        noBn
            .read(assistantPickerProvider.notifier)
            .preview(AssistantVoice.male),
      );
      await pumpEventQueue();
      expect(noBnTts.spoken.single, (
        "Hi, I'm Rohan. It's 8 AM: time for your morning medicine.",
        'en',
        TtsGender.male,
      ));
    });

    test('leaving the screen mid-preview stops the voice', () async {
      final (container, tts) = make();
      final sub = container.listen(assistantPickerProvider, (_, _) {});
      unawaited(
        container
            .read(assistantPickerProvider.notifier)
            .preview(AssistantVoice.female),
      );
      await pumpEventQueue();
      expect(tts.isPlaying, isTrue);

      sub.close(); // autoDispose
      await pumpEventQueue();
      expect(tts.isPlaying, isFalse);
    });
  });

  group('TtsService.chooseVoice', () {
    const enUsFemale = TtsVoice(
      name: 'Samantha',
      locale: 'en-US',
      gender: TtsGender.female,
    );
    const enGbMale = TtsVoice(
      name: 'Daniel',
      locale: 'en-GB',
      gender: TtsGender.male,
    );
    const enInMale = TtsVoice(
      name: 'Rishi',
      locale: 'en-IN',
      gender: TtsGender.male,
    );

    test('right gender, then the phone region', () {
      final voices = [enUsFemale, enGbMale, enInMale];
      expect(
        TtsService.chooseVoice(
          voices,
          languageCode: 'en',
          gender: TtsGender.male,
          preferredRegion: 'IN',
        ),
        (voice: enInMale, genderMatched: true),
      );
      expect(
        TtsService.chooseVoice(
          voices,
          languageCode: 'en',
          gender: TtsGender.female,
        )?.voice,
        enUsFemale,
      );
    });

    test('offline first; unknown gender falls back to pitch', () {
      const online = TtsVoice(
        name: 'bn-in-x-bnf-network',
        locale: 'bn-IN',
        networkRequired: true,
      );
      const offline = TtsVoice(name: 'bn-in-x-bnf-local', locale: 'bn_IN');
      expect(
        TtsService.chooseVoice(
          [online, offline],
          languageCode: 'bn',
          gender: TtsGender.male,
        ),
        (voice: offline, genderMatched: false),
      );
    });

    test('no voice for the language', () {
      expect(
        TtsService.chooseVoice(
          [enUsFemale],
          languageCode: 'hi',
          gender: TtsGender.female,
        ),
        isNull,
      );
    });

    test('parses engine maps', () {
      expect(
        TtsVoice.fromMap({
          'name': 'Lekha',
          'locale': 'hi-IN',
          'gender': 'female',
          'identifier': 'com.apple.voice.compact.hi-IN.Lekha',
        })?.knownGender,
        TtsGender.female,
      );
      expect(
        TtsVoice.fromMap({
          'name': 'x',
          'locale': 'en-US',
          'network_required': '1',
        })?.networkRequired,
        isTrue,
      );
      expect(TtsVoice.fromMap({'name': 'x'}), isNull);
      expect(TtsVoice.fromMap('bad'), isNull);
    });
  });

  group('AccountValidator', () {
    test('email or phone', () {
      for (final ok in [
        'amma@example.com',
        '  a.b+c@mail.co.uk ',
        '+880 1712-345678',
        '(020) 7946 0958',
      ]) {
        expect(AccountValidator.identifier(ok), isNull, reason: ok);
      }
      expect(AccountValidator.identifier(''), IdentifierError.required);
      expect(AccountValidator.identifier('   '), IdentifierError.required);
      for (final bad in [
        'amma',
        'amma@',
        'amma@mail',
        'a b@mail.com',
        '12345',
        '+1234567890123456',
        "1' OR '1'='1",
        '${'a' * 250}@x.com',
      ]) {
        expect(
          AccountValidator.identifier(bad),
          IdentifierError.invalid,
          reason: bad,
        );
      }
    });

    test('password', () {
      expect(AccountValidator.password(''), PasswordError.required);
      expect(AccountValidator.password('1234567'), PasswordError.tooShort);
      expect(AccountValidator.password('12345678'), isNull);
    });
  });

  group('AccountController', () {
    ProviderContainer make(AuthRepo auth) {
      final container = ProviderContainer(
        overrides: [authRepoProvider.overrideWithValue(auth)],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('stub: not available, onboarding not finished', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final sub = container.listen(accountProvider, (_, _) {});
      addTearDown(sub.close);

      final outcome = await container
          .read(accountProvider.notifier)
          .createAccount(identifier: 'a@b.co', password: '12345678');
      expect(outcome, AccountOutcome.unavailable);
      expect(sub.read(), isNull);
      expect(await _storage.read(key: KeyConst.onboardingDone), isNull);
    });

    test('success finishes onboarding; identifier is trimmed', () async {
      final auth = FakeAuthRepo();
      final container = make(auth);
      final sub = container.listen(accountProvider, (_, _) {});
      addTearDown(sub.close);

      final outcome = await container
          .read(accountProvider.notifier)
          .createAccount(identifier: ' a@b.co ', password: '12345678');
      expect(outcome, AccountOutcome.done);
      expect(auth.calls, ['create:a@b.co']);
      expect(await _storage.read(key: KeyConst.onboardingDone), 'true');
    });

    test('server error → failed; a second tap while busy is ignored', () async {
      final auth = FakeAuthRepo(Exception('500'));
      final container = make(auth);
      final sub = container.listen(accountProvider, (_, _) {});
      addTearDown(sub.close);
      final notifier = container.read(accountProvider.notifier);

      final first = notifier.signInWith(AuthMethod.google);
      expect(sub.read(), AuthMethod.google);
      expect(await notifier.skip(), AccountOutcome.ignored);
      expect(await first, AccountOutcome.failed);
      expect(sub.read(), isNull);
      expect(await _storage.read(key: KeyConst.onboardingDone), isNull);
    });

    test('Skip finishes onboarding', () async {
      final container = make(FakeAuthRepo());
      final sub = container.listen(accountProvider, (_, _) {});
      addTearDown(sub.close);
      expect(
        await container.read(accountProvider.notifier).skip(),
        AccountOutcome.done,
      );
      expect(await _storage.read(key: KeyConst.onboardingDone), 'true');
    });
  });

  // ===========================================================================
  // Screens
  // ===========================================================================

  group('Screens', () {
    late FakePermissionService permissions;
    late FakeTtsService tts;

    Future<void> pump(
      WidgetTester tester,
      Widget screen, {
      AppThemeMode mode = AppThemeMode.standard,
      AppLanguage language = AppLanguage.english,
      double textScale = 1,
      Size size = const Size(402, 874),
      Map<AppPermission, PermissionAccess>? access,
      String? savedName,
    }) async {
      permissions = FakePermissionService(access: access);
      tts = FakeTtsService();
      tester.view.physicalSize = size * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            savedLanguageProvider.overrideWithValue(language),
            savedUserNameProvider.overrideWithValue(savedName),
            permissionServiceProvider.overrideWithValue(permissions),
            ttsServiceProvider.overrideWithValue(tts),
          ],
          child: MaterialApp(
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
            home: screen,
          ),
        ),
      );
      await tester.pump();
    }

    /// Lets a push (Cupertino, ~400 ms) and button loaders finish. Fixed
    /// pumps: the gallery and the listening orb loop forever.
    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    bool cardSelected(WidgetTester tester, String title) => tester
        .widget<AppCard>(
          find.ancestor(of: find.text(title), matching: find.byType(AppCard)),
        )
        .selected;

    testWidgets('4 Who is it for: select, Continue saves and goes on', (
      tester,
    ) async {
      await pump(tester, const UserTypeScreen());

      expect(find.text('Who will use MediBela?'), findsOneWidget);
      expect(find.text('We tune reminders and text size to fit.'), findsOne);
      expect(find.byType(UserTypeCard), findsNWidgets(3));
      expect(cardSelected(tester, 'For myself'), isTrue);
      // The layout fix: subtitles are not cut off.
      expect(
        find.text('Simple dosing with a parent-controlled view'),
        findsOne,
      );

      await tester.tap(find.text('For my child'));
      await tester.pump();
      expect(cardSelected(tester, 'For my child'), isTrue);
      expect(cardSelected(tester, 'For myself'), isFalse);

      // Cards keep the Figma minimum height.
      final card = tester.getSize(
        find.ancestor(
          of: find.text('For my child'),
          matching: find.byType(AppCard),
        ),
      );
      expect(card.height, greaterThanOrEqualTo(AppSizes.choiceCardMinHeight));

      await tester.tap(find.text('Continue'));
      await settle(tester);
      expect(await _storage.read(key: KeyConst.userType), 'child');
      final next = tester.widget<UserNameScreen>(find.byType(UserNameScreen));
      expect(next.type, UserType.child);
    });

    testWidgets('4b Your name: required, Continue saves and goes on', (
      tester,
    ) async {
      await pump(tester, const UserNameScreen(type: UserType.myself));

      expect(find.text('What should we call you?'), findsOneWidget);
      expect(
        find.text(
          'We use it on Home and in reminders, like '
          '“Time for your medicine, Sarah”.',
        ),
        findsOneWidget,
      );
      expect(find.text('Your first name'), findsOneWidget);
      expect(
        find.text(
          'You can change this later in Account. It stays on this phone.',
        ),
        findsOneWidget,
      );

      // Empty → error, nothing saved, still here.
      await tester.tap(find.text('Continue'));
      await settle(tester);
      expect(find.text('Please enter your name'), findsOneWidget);
      expect(find.byType(PermissionsScreen), findsNothing);
      expect(await _storage.read(key: KeyConst.displayName), isNull);

      // Symbols only → error.
      await tester.enterText(find.byType(TextField), '<b>!!');
      await tester.pump();
      expect(find.text('Use letters only'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '  Noyon   Ahmed ');
      await tester.pump();
      await tester.tap(find.text('Continue'));
      await settle(tester);
      expect(await _storage.read(key: KeyConst.displayName), 'Noyon Ahmed');
      expect(find.byType(PermissionsScreen), findsOneWidget);
    });

    testWidgets('4b Your name: starts with the saved name', (tester) async {
      await _storage.write(key: KeyConst.displayName, value: 'Aria');
      await pump(
        tester,
        const UserNameScreen(type: UserType.myself),
        savedName: 'Aria',
      );
      expect(find.text('Aria'), findsOneWidget);
    });

    testWidgets('4b Your name: caregiver and child talk about them', (
      tester,
    ) async {
      await pump(tester, const UserNameScreen(type: UserType.caregiver));
      expect(find.text('What do you call them?'), findsOneWidget);
      expect(
        find.text(
          'We use it on Home and in reminders, like '
          '“Time for Mum\'s medicine”.',
        ),
        findsOneWidget,
      );
      expect(find.text('Their name'), findsOneWidget);

      await pump(tester, const UserNameScreen(type: UserType.child));
      expect(find.text("What's your child's name?"), findsOneWidget);
      expect(
        find.text(
          'We use it on Home and in reminders, like '
          '“Time for Mia\'s medicine”.',
        ),
        findsOneWidget,
      );
      expect(find.text("Your child's first name"), findsOneWidget);
    });

    bool switchOn(WidgetTester tester, String title) => tester
        .widget<AppSwitch>(
          find.descendant(
            of: find.ancestor(
              of: find.text(title),
              matching: find.byType(AppListTile),
            ),
            matching: find.byType(AppSwitch),
          ),
        )
        .value;

    testWidgets('5 Permissions: a switch asks for its own permission', (
      tester,
    ) async {
      await pump(tester, const PermissionsScreen());
      await tester.pump();

      expect(find.text('Allow what reminders need'), findsOneWidget);
      expect(find.byType(AppSwitch), findsNWidgets(4));
      for (final t in [
        'Notifications',
        'Exact alarms',
        'Camera',
        'Microphone',
      ]) {
        expect(switchOn(tester, t), isFalse, reason: t);
      }
      expect(find.text('Allow and continue'), findsNothing);
      expect(find.text('Not now'), findsNothing);

      // Tapping anywhere on the row toggles it (full-row tap target).
      await tester.tap(find.text('Scan medicine packs'));
      await tester.pump();
      await tester.pump();
      expect(permissions.requested, [AppPermission.camera]);
      expect(switchOn(tester, 'Camera'), isTrue);

      // Turning it off can't revoke: a dialog offers the phone's Settings.
      await tester.tap(find.text('Scan medicine packs'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Change this in Settings'), findsOneWidget);
      await tester.tap(find.text('Open Settings'));
      await settle(tester);
      expect(permissions.settingsOpened, 1);
      expect(switchOn(tester, 'Camera'), isTrue);

      await tester.tap(find.text('Continue'));
      await settle(tester);
      expect(permissions.requested, [AppPermission.camera]);
      expect(find.byType(SafetyNoteScreen), findsOneWidget);
    });

    testWidgets('5 Permissions: Cancel keeps the switch and Settings shut', (
      tester,
    ) async {
      await pump(
        tester,
        const PermissionsScreen(),
        access: {
          AppPermission.microphone: PermissionAccess.blockedUntilSettings,
        },
      );
      await tester.pump();
      await tester.tap(find.text('Talk to your assistant'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Change this in Settings'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await settle(tester);
      expect(permissions.settingsOpened, 0);
      expect(permissions.requested, isEmpty);
      expect(switchOn(tester, 'Microphone'), isFalse);
    });

    testWidgets('6 Safety note: mandatory copy, then the assistant', (
      tester,
    ) async {
      await pump(tester, const SafetyNoteScreen());
      expect(find.text('A helper, not a doctor'), findsOneWidget);
      expect(
        find.text(
          'MediBela reminds you and keeps your records. It does not give '
          'medical advice or diagnose. Always follow your doctor or '
          'pharmacist.',
        ),
        findsOneWidget,
      );
      expect(find.text('Works without internet'), findsOneWidget);

      await tester.tap(find.text('I understand'));
      await settle(tester);
      expect(find.byType(AssistantScreen), findsOneWidget);
    });

    testWidgets('7 Choose assistant: select, preview, Continue saves', (
      tester,
    ) async {
      await pump(tester, const AssistantScreen());
      expect(find.text('Pick your voice assistant'), findsOneWidget);
      expect(find.text('The assistant never gives medical advice.'), findsOne);
      expect(cardSelected(tester, 'Aria'), isTrue);

      // Both cards are the same height (side by side).
      final aria = find.ancestor(
        of: find.text('Aria'),
        matching: find.byType(AppCard),
      );
      final rohan = find.ancestor(
        of: find.text('Rohan'),
        matching: find.byType(AppCard),
      );
      expect(tester.getSize(aria).height, tester.getSize(rohan).height);

      await tester.tap(find.text('Rohan'));
      await tester.pump();
      expect(cardSelected(tester, 'Rohan'), isTrue);

      // Preview: Rohan speaks while his orb listens; it stops with the voice.
      final previews = find.text('Preview');
      expect(previews, findsNWidgets(2));
      expect(
        tester.getSize(find.bySemanticsLabel("Preview Rohan's voice")).height,
        greaterThanOrEqualTo(AppSizes.minTap),
      );
      await tester.tap(previews.last);
      await tester.pump();
      AssistantOrbState orbState(String name) => tester
          .widget<AppAssistantOrb>(
            find.descendant(
              of: find.ancestor(
                of: find.text(name),
                matching: find.byType(AppCard),
              ),
              matching: find.byType(AppAssistantOrb),
            ),
          )
          .state;
      expect(orbState('Rohan'), AssistantOrbState.listening);
      expect(orbState('Aria'), AssistantOrbState.still);
      expect(tts.spoken.single.$3, TtsGender.male);
      tts.finish();
      await tester.pump();
      expect(orbState('Rohan'), AssistantOrbState.still);

      await tester.tap(find.text('Continue'));
      await settle(tester);
      expect(await _storage.read(key: KeyConst.assistantVoice), 'male');
      expect(find.byType(AccountScreen), findsOneWidget);
    });

    testWidgets('8 Account: validation, stub message, nothing saved', (
      tester,
    ) async {
      await pump(tester, const AccountScreen());
      expect(find.text('Save your records safely'), findsOneWidget);
      expect(find.text('Google'), findsOneWidget);
      expect(find.text('Apple'), findsOneWidget);

      await tester.tap(find.text('Create account'));
      await tester.pump();
      expect(find.text('Enter your email or phone number'), findsOneWidget);
      expect(find.text('Enter a password'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'amma@');
      await tester.enterText(find.byType(TextField).last, 'short');
      await tester.pump();
      expect(find.text('Enter a valid email or phone number'), findsOneWidget);
      expect(find.text('Use at least 8 characters'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'amma@mail.com');
      await tester.enterText(find.byType(TextField).last, 'long-enough');
      await tester.tap(find.text('Create account'));
      await settle(tester);
      expect(
        find.text(
          "Accounts aren't available yet. You can skip and use MediBela "
          'offline.',
        ),
        findsOneWidget,
      );
      expect(find.byType(AccountScreen), findsOneWidget);
      expect(await _storage.read(key: KeyConst.onboardingDone), isNull);
    });

    testWidgets('8 Account: Skip finishes onboarding and leaves', (
      tester,
    ) async {
      await pump(tester, const AccountScreen());
      await tester.tap(find.text('Skip, use offline'));
      await settle(tester);
      expect(await _storage.read(key: KeyConst.onboardingDone), 'true');
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(AccountScreen), findsNothing);
    });

    testWidgets('RTL: icons sit on the right of their text', (tester) async {
      await pump(tester, const UserTypeScreen(), language: AppLanguage.arabic);
      final card = find.byType(UserTypeCard).first;
      final icon = find.descendant(of: card, matching: find.byType(AppSvg));
      final title = find.descendant(of: card, matching: find.byType(Text));
      expect(
        tester.getCenter(icon).dx,
        greaterThan(tester.getCenter(title.first).dx),
      );
      // Icon square starts at the right margin + card padding; the icon is
      // centred in it.
      const squareRight = 402 - AppSpacing.screen - AppSpacing.md;
      expect(
        tester.getTopRight(icon).dx,
        closeTo(
          squareRight - (AppSizes.choiceIconBox - AppSizes.choiceIcon) / 2,
          1,
        ),
      );
    });

    // Every step, in the hardest layouts: Elder + 200 % text on a small
    // phone, High contrast, and Arabic (RTL). No overflow allowed.
    const screens = <String, Widget>{
      'who': UserTypeScreen(),
      'name (myself)': UserNameScreen(type: UserType.myself),
      'name (caregiver)': UserNameScreen(type: UserType.caregiver),
      'name (child)': UserNameScreen(type: UserType.child),
      'permissions': PermissionsScreen(),
      'safety': SafetyNoteScreen(),
      'assistant': AssistantScreen(),
      'account': AccountScreen(),
    };
    for (final MapEntry(key: name, value: screen) in screens.entries) {
      testWidgets('$name: Elder, 200 % text, small phone', (tester) async {
        await pump(
          tester,
          screen,
          mode: AppThemeMode.elder,
          textScale: 2,
          size: const Size(320, 568),
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('$name: High contrast, Bangla', (tester) async {
        await pump(
          tester,
          screen,
          mode: AppThemeMode.highContrast,
          language: AppLanguage.bangla,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('$name: Arabic', (tester) async {
        await pump(tester, screen, language: AppLanguage.arabic);
        expect(tester.takeException(), isNull);
        expect(
          Directionality.of(tester.element(find.byType(AppScaffold))),
          TextDirection.rtl,
        );
      });
    }
  });
}
