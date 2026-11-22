import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:intl/number_symbols.dart';
import 'package:intl/number_symbols_data.dart';

import '../../l10n/app_localizations.dart';

export '../../l10n/app_localizations.dart';

/// Translated strings: `Text(context.l10n.continueButton)`.
///
/// Strings live in `lib/l10n/app_<code>.arb` (English is the template);
/// `AppLocalizations` is generated from them by `flutter gen-l10n`.
extension AppL10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Which digits numbers, times and dates use.
///
/// Bangla has its own digits (০১২৩), and `intl` uses them for Bangla by
/// default. Many users prefer 0–9 for medicine doses and times, so the app
/// defaults to 0–9 in every language. (Hindi and Arabic already default to
/// 0–9 in `intl`.)
///
/// TODO(settings): offer "Use Bangla digits" in Settings; call
/// [useNativeDigits] with the choice at start-up and when it changes.
class AppDigits {
  AppDigits._();

  /// Original symbols, kept so [useNativeDigits] can switch back.
  static final Map<String, NumberSymbols> _native = {};

  /// [native] false (default): 0–9 for every supported language.
  static void useNativeDigits({bool native = false}) {
    for (final locale in AppLocalizations.supportedLocales) {
      final code = locale.languageCode;
      DateFormat.useNativeDigitsByDefaultFor(code, native);

      final current = numberFormatSymbols[code];
      if (current == null) continue;
      final original = _native.putIfAbsent(code, () => current);
      numberFormatSymbols[code] = native || original.ZERO_DIGIT == '0'
          ? original
          : _withLatinZero(original);
    }
  }

  static NumberSymbols _withLatinZero(NumberSymbols s) => NumberSymbols(
    NAME: s.NAME,
    DECIMAL_SEP: s.DECIMAL_SEP,
    GROUP_SEP: s.GROUP_SEP,
    PERCENT: s.PERCENT,
    ZERO_DIGIT: '0',
    PLUS_SIGN: s.PLUS_SIGN,
    MINUS_SIGN: s.MINUS_SIGN,
    EXP_SYMBOL: s.EXP_SYMBOL,
    PERMILL: s.PERMILL,
    INFINITY: s.INFINITY,
    NAN: s.NAN,
    DECIMAL_PATTERN: s.DECIMAL_PATTERN,
    SCIENTIFIC_PATTERN: s.SCIENTIFIC_PATTERN,
    PERCENT_PATTERN: s.PERCENT_PATTERN,
    CURRENCY_PATTERN: s.CURRENCY_PATTERN,
    DEF_CURRENCY_CODE: s.DEF_CURRENCY_CODE,
  );
}
