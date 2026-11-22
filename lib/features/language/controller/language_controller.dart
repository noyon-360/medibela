import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_language.dart';
import '../repo/language_repo.dart';

// =============================================================================
// App language (app-wide)
// =============================================================================

/// The language saved on this device, read by [AppInitializer] before the
/// first frame and passed in with an override. Null = never chosen (first
/// launch → the splash opens the Language screen).
///
/// It is the value at start-up only; use [languageProvider] for the
/// current language.
final savedLanguageProvider = Provider<AppLanguage?>((ref) => null);

/// The app's current language. `MaterialApp` watches it for its locale
/// (Arabic → right-to-left) and theme (fonts, line height, text size).
///
/// App-wide and long-lived, so NOT autoDispose. The state is a single enum,
/// so no State class is needed (like `themeModeProvider`).
///
///   ref.watch(languageProvider)                         // read + rebuild
///   await ref.read(languageProvider.notifier).set(lang) // change + save
final languageProvider = NotifierProvider<LanguageController, AppLanguage>(
  LanguageController.new,
);

class LanguageController extends Notifier<AppLanguage> {
  @override
  AppLanguage build() =>
      ref.read(savedLanguageProvider) ?? AppLanguage.fallback;

  /// Switches the app to [language] at once and saves it.
  ///
  /// If saving fails, the language still applies for this session and the
  /// user is asked again next launch; onboarding is never blocked by it.
  Future<void> set(AppLanguage language) async {
    state = language;
    try {
      await ref.read(languageRepoProvider).save(language);
    } on Exception {
      // Nothing to log: no PII, and the fallback above is safe.
    }
  }
}

// =============================================================================
// Language screen (onboarding)
// =============================================================================

/// The Language screen's own state: the highlighted row and the search text.
///
/// `.autoDispose`: thrown away when the screen closes. A row tap only
/// highlights; [LanguagePickerController.confirm] (Continue) applies it to
/// [languageProvider].
///
///   ref.watch(languagePickerProvider.select((s) => s.selected)) // rows
///   ref.watch(languagePickerProvider.select((s) => s.query))    // list
final languagePickerProvider =
    NotifierProvider.autoDispose<LanguagePickerController, LanguagePickerState>(
      LanguagePickerController.new,
    );

@immutable
class LanguagePickerState {
  const LanguagePickerState({required this.selected, this.query = ''});

  final AppLanguage selected;
  final String query;

  LanguagePickerState copyWith({AppLanguage? selected, String? query}) {
    return LanguagePickerState(
      selected: selected ?? this.selected,
      query: query ?? this.query,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LanguagePickerState &&
          other.selected == selected &&
          other.query == query;

  @override
  int get hashCode => Object.hash(selected, query);
}

class LanguagePickerController extends Notifier<LanguagePickerState> {
  /// Starts on the current language (English by default, as in Figma).
  /// `read`, not `watch`: confirming must not reset the screen.
  @override
  LanguagePickerState build() =>
      LanguagePickerState(selected: ref.read(languageProvider));

  void select(AppLanguage language) =>
      state = state.copyWith(selected: language);

  /// Search box text. Capped so a pasted wall of text can't slow the list.
  void search(String query) {
    final q = query.length > _maxQuery ? query.substring(0, _maxQuery) : query;
    state = state.copyWith(query: q);
  }

  static const _maxQuery = 40;

  /// Continue: apply and save the highlighted language.
  Future<void> confirm() =>
      ref.read(languageProvider.notifier).set(state.selected);
}
