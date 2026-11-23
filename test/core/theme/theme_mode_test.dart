import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medibela/core/constants/key_constants.dart';
import 'package:medibela/core/theme/app_theme.dart';
import 'package:medibela/core/theme/theme_mode_repo.dart';
import 'package:medibela/core/theme/theme_provider.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  const repo = ThemeModeRepo(FlutterSecureStorage());
  const storage = FlutterSecureStorage();

  group('ThemeModeRepo', () {
    test('nothing saved reads as null', () async {
      expect(await repo.read(), isNull);
    });

    test('saves every mode as a stable code and reads it back', () async {
      const codes = {
        AppThemeMode.standard: 'standard',
        AppThemeMode.elder: 'elder',
        AppThemeMode.highContrast: 'high_contrast',
      };
      for (final MapEntry(key: mode, value: code) in codes.entries) {
        await repo.save(mode);
        expect(await storage.read(key: KeyConst.colourMode), code);
        expect(await repo.read(), mode);
      }
    });

    test('tampered values count as not chosen', () async {
      for (final value in ['highContrast', 'ELDER', '2', '', '<script>']) {
        FlutterSecureStorage.setMockInitialValues({KeyConst.colourMode: value});
        expect(await repo.read(), isNull, reason: value);
      }
    });

    test('clear removes only the colour mode', () async {
      FlutterSecureStorage.setMockInitialValues({
        KeyConst.colourMode: 'elder',
        KeyConst.appLanguage: 'bn',
      });
      await repo.clear();
      expect(await repo.read(), isNull);
      expect(await storage.read(key: KeyConst.appLanguage), 'bn');
    });
  });

  group('themeModeProvider', () {
    test('defaults to Standard when nothing was saved', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(container.read(themeModeProvider), AppThemeMode.standard);
    });

    test('starts from the mode AppInitializer read', () {
      final container = ProviderContainer(
        overrides: [
          savedThemeModeProvider.overrideWithValue(AppThemeMode.elder),
        ],
      );
      addTearDown(container.dispose);
      expect(container.read(themeModeProvider), AppThemeMode.elder);
    });

    test('set applies the mode and saves it', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await container
          .read(themeModeProvider.notifier)
          .set(AppThemeMode.highContrast);

      expect(container.read(themeModeProvider), AppThemeMode.highContrast);
      expect(await repo.read(), AppThemeMode.highContrast);
    });
  });
}
