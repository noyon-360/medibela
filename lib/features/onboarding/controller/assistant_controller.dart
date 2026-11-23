import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/common/widgets/app_assistant_orb.dart';
import '../../../core/providers/core_provider.dart';
import '../../../core/services/tts_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../language/controller/language_controller.dart';
import '../../language/models/app_language.dart';
import '../models/assistant_option.dart';
import '../repo/onboarding_repo.dart';

/// "7 Choose assistant": the selected voice and the one being previewed.
///
/// `.autoDispose`: screen state; the choice is saved by
/// [AssistantPickerController.confirm]. The voice is stopped in
/// `ref.onDispose`, so leaving mid-preview leaves no sound playing.
/// Speech goes through [ttsServiceProvider] (watched, app-wide service).
///
///   ref.watch(assistantPickerProvider.select((s) => s.selected == v))
///   ref.watch(assistantPickerProvider.select((s) => s.previewing == v))
final assistantPickerProvider =
    NotifierProvider.autoDispose<
      AssistantPickerController,
      AssistantPickerState
    >(AssistantPickerController.new);

@immutable
class AssistantPickerState {
  const AssistantPickerState({required this.selected, this.previewing});

  final AssistantVoice selected;

  /// The voice whose preview is playing (its orb shows the listening
  /// wave), or null.
  final AssistantVoice? previewing;

  // No copyWith: `previewing` must be able to go back to null, so each
  // action builds the state it wants (CLAUDE.md §4).

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AssistantPickerState &&
          other.selected == selected &&
          other.previewing == previewing;

  @override
  int get hashCode => Object.hash(selected, previewing);
}

class AssistantPickerController extends Notifier<AssistantPickerState> {
  late TtsService _tts;

  /// Bumped by every preview and stop, so an old preview that ends late
  /// doesn't clear a newer one.
  int _previewId = 0;

  /// Figma: Aria is selected at first.
  @override
  AssistantPickerState build() {
    _tts = ref.watch(ttsServiceProvider);
    // Leaving the screen mid-preview stops the voice (a no-op when
    // nothing is playing; `state` can't be read here).
    ref.onDispose(() {
      _previewId++;
      unawaited(_safeStop());
    });
    return const AssistantPickerState(selected: AssistantOption.fallback);
  }

  void select(AssistantVoice voice) => state = AssistantPickerState(
    selected: voice,
    previewing: state.previewing,
  );

  /// "Preview": speaks a short sample in [voice] while its orb shows the
  /// listening wave. Tapping the same Preview again stops it; tapping the
  /// other one switches.
  ///
  /// The sample is in the app language, or in English if the phone has no
  /// voice for it (e.g. no Bangla voice installed). A speech error just
  /// ends the preview.
  Future<void> preview(AssistantVoice voice) async {
    if (state.previewing == voice) return stopPreview();
    final id = ++_previewId;
    state = AssistantPickerState(selected: state.selected, previewing: voice);
    try {
      var language = ref.read(languageProvider);
      if (!await _tts.hasVoiceFor(language.code)) {
        language = AppLanguage.english;
      }
      if (!_isCurrent(id)) return;
      final l10n = lookupAppLocalizations(language.locale);
      await _tts.speak(
        l10n.assistantPreviewSample(voice.displayName(l10n)),
        languageCode: language.code,
        gender: voice.ttsGender,
      );
    } on Exception {
      // No engine / plugin error: nothing to log, the preview just ends.
    }
    if (!_isCurrent(id)) return;
    state = AssistantPickerState(selected: state.selected);
  }

  bool _isCurrent(int id) => ref.mounted && id == _previewId;

  void stopPreview() {
    _previewId++;
    if (state.previewing == null) return;
    unawaited(_safeStop());
    state = AssistantPickerState(selected: state.selected);
  }

  Future<void> _safeStop() async {
    try {
      await _tts.stop();
    } on Exception {
      // Already stopped or no engine.
    }
  }

  /// Continue: stop any preview and save the voice. A storage error
  /// doesn't block onboarding (Aria is the fallback).
  Future<void> confirm() async {
    stopPreview();
    final repo = ref.read(onboardingRepoProvider);
    try {
      await repo.saveAssistantVoice(state.selected);
    } on Exception {
      // Nothing to log; the fallback is safe.
    }
  }
}
