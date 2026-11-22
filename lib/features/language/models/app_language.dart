import 'dart:ui';

import '../../../core/theme/app_typography.dart';
import '../../../l10n/app_localizations.dart';

/// The languages MediBela launches with (Figma "2 Language", 29:147).
///
/// To add one: a value here, an `lib/l10n/app_<code>.arb` file, and its
/// font in pubspec + [AppFonts] if the script is new.
enum AppLanguage {
  english('en', 'English', 'English', AppScript.latin),
  bangla('bn', 'বাংলা', 'Bangla', AppScript.bengali),
  arabic('ar', 'العربية', 'Arabic', AppScript.arabic),
  hindi('hi', 'हिन्दी', 'Hindi', AppScript.devanagari),
  spanish('es', 'Español', 'Spanish', AppScript.latin),
  french('fr', 'Français', 'French', AppScript.latin);

  const AppLanguage(this.code, this.nativeName, this.englishName, this.script);

  /// ISO 639-1 code, also the value saved in secure storage.
  final String code;

  /// The name in its own script. Always shown in that script, so users can
  /// find their language even if the app is in the wrong one.
  final String nativeName;

  /// The English name (search also matches it).
  final String englishName;

  final AppScript script;

  /// Default before the user chooses.
  static const fallback = AppLanguage.english;

  Locale get locale => Locale(code);

  bool get isRtl => script == AppScript.arabic;

  /// The language for a saved [code]; null for anything unknown (a
  /// tampered or old value), so callers fall back to [fallback].
  static AppLanguage? fromCode(String? code) {
    for (final l in values) {
      if (l.code == code) return l;
    }
    return null;
  }

  /// This language's name written in the current app language
  /// ("Bangla" in English, "ইংরেজি" for English in Bangla).
  String localizedName(AppLocalizations l10n) => switch (this) {
    english => l10n.languageNameEnglish,
    bangla => l10n.languageNameBangla,
    arabic => l10n.languageNameArabic,
    hindi => l10n.languageNameHindi,
    spanish => l10n.languageNameSpanish,
    french => l10n.languageNameFrench,
  };

  /// True when [query] matches the native, English or [localized] name,
  /// or the code. Case-insensitive; an empty query matches everything.
  bool matches(String query, {String? localized}) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return [
      nativeName,
      englishName,
      ?localized,
      code,
    ].any((name) => name.toLowerCase().contains(q));
  }
}
