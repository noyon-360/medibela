import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/language/controller/language_controller.dart';
import '../../features/language/repo/language_repo.dart';
import '../../features/onboarding/controller/onboarding_controller.dart';
import '../../features/onboarding/repo/onboarding_repo.dart';
import '../utils/l10n.dart';
import 'core_provider.dart';

/// Bootstraps everything the app needs before [runApp] and hands back the
/// [ProviderContainer] that `main` passes to [UncontrolledProviderScope].
///
/// Today:
/// - the saved app language (secure storage), so the first frame is
///   already in the right language and direction;
/// - whether onboarding is finished (the splash opens Home when it is,
///   the Language screen when not);
/// - 0–9 digits in every language ([AppDigits]);
/// - the Noto font licence for Settings → Licences.
///
/// Later: encrypted local DB, notification / alarm scheduling, and other
/// saved settings (e.g. the colour mode).
class AppInitializer {
  const AppInitializer._();

  static Future<ProviderContainer> initializeApp() async {
    WidgetsFlutterBinding.ensureInitialized();
    LicenseRegistry.addLicense(_fontLicenses);
    AppDigits.useNativeDigits();

    final storage = createSecureStorage();
    final (savedLanguage, onboardingDone) = await (
      LanguageRepo(storage).read(),
      OnboardingRepo(storage).isDone(),
    ).wait;

    return ProviderContainer(
      overrides: [
        savedLanguageProvider.overrideWithValue(savedLanguage),
        savedOnboardingDoneProvider.overrideWithValue(onboardingDone),
      ],
    );
  }

  /// SIL Open Font License for the bundled Noto fonts.
  static Stream<LicenseEntry> _fontLicenses() async* {
    final text = await rootBundle.loadString('assets/licenses/noto_ofl.txt');
    yield LicenseEntryWithLineBreaks(const [
      'Noto Sans Bengali',
      'Noto Sans Devanagari',
      'Noto Sans Arabic',
    ], text);
  }
}
