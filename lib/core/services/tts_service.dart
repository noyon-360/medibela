import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Which kind of voice to speak with. Kept separate from the assistant's
/// own `AssistantVoice`, so this service doesn't depend on any feature.
enum TtsGender { female, male }

/// One voice installed on the phone, as the speech engine reports it.
@immutable
class TtsVoice {
  const TtsVoice({
    required this.name,
    required this.locale,
    this.gender,
    this.identifier,
    this.networkRequired = false,
  });

  /// Parses one entry of `FlutterTts.getVoices`. Null if it has no name
  /// or locale.
  static TtsVoice? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final name = raw['name'];
    final locale = raw['locale'];
    if (name is! String || locale is! String) return null;
    final gender = switch (raw['gender']) {
      'female' => TtsGender.female,
      'male' => TtsGender.male,
      _ => null,
    };
    final identifier = raw['identifier'];
    return TtsVoice(
      name: name,
      locale: locale,
      gender: gender,
      identifier: identifier is String ? identifier : null,
      networkRequired: raw['network_required'] == '1',
    );
  }

  final String name;

  /// BCP-47 tag from the engine, e.g. `en-US`, `bn-IN` (Android may use
  /// `_`).
  final String locale;

  /// iOS 13+ reports it. Android doesn't, so this is usually null there.
  final TtsGender? gender;

  /// iOS voice identifier (the most reliable way to pick it again).
  final String? identifier;

  /// Android: the voice streams from the engine's servers.
  final bool networkRequired;

  /// `en` for `en-US` / `en_us`.
  String get language => locale.toLowerCase().split(RegExp('[-_]')).first;

  /// `US` for `en-US`, or null.
  String? get region {
    final parts = locale.split(RegExp('[-_]'));
    return parts.length > 1 ? parts[1].toUpperCase() : null;
  }

  /// The gender from the engine, or guessed from a name such as
  /// "en-us-x-female-local". Null when unknown.
  TtsGender? get knownGender {
    if (gender != null) return gender;
    final n = name.toLowerCase();
    if (n.contains('female')) return TtsGender.female;
    if (RegExp(r'(^|[^a-z])male').hasMatch(n)) return TtsGender.male;
    return null;
  }

  /// The map `FlutterTts.setVoice` expects.
  Map<String, String> toMap() => {
    'name': name,
    'locale': locale,
    'identifier': ?identifier,
  };

  @override
  bool operator ==(Object other) =>
      other is TtsVoice &&
      other.name == name &&
      other.locale == locale &&
      other.gender == gender &&
      other.identifier == identifier &&
      other.networkRequired == networkRequired;

  @override
  int get hashCode =>
      Object.hash(name, locale, gender, identifier, networkRequired);
}

/// The voice chosen by [TtsService.chooseVoice], and whether its gender
/// really matches (if not, the pitch is changed instead).
typedef TtsVoiceChoice = ({TtsVoice voice, bool genderMatched});

/// On-device text-to-speech (iOS AVSpeechSynthesizer, Android
/// TextToSpeech) through `flutter_tts`.
///
/// Used for the assistant's voice preview now, and later for reading
/// reminders aloud.
///
/// Privacy: the app sends nothing anywhere itself. On Android, some
/// engine voices stream from the engine maker's servers, so offline voices
/// are preferred. Only pass text that is fine for the speech engine to
/// see.
class TtsService {
  TtsService([FlutterTts? tts]) : _tts = tts;

  FlutterTts? _tts;
  Future<void>? _setup;
  List<TtsVoice>? _voices;

  /// Completes when the current utterance ends (done, error or [stop]).
  /// Needed because flutter_tts never completes `speak()` after a stop on
  /// iOS.
  Completer<void>? _current;

  /// Longest wait for one utterance, in case the engine never reports
  /// back (e.g. no engine installed).
  static const maxUtterance = Duration(seconds: 20);

  /// Pitch used when the engine has no voice of the wanted gender, so the
  /// two assistant voices still sound different.
  static const femalePitch = 1.15;
  static const malePitch = 0.85;

  /// A calm speaking rate (older users). Each platform's "normal" differs:
  /// 0.5 on iOS, 1.0 on Android.
  static double get _rate => Platform.isIOS ? 0.45 : 0.9;

  FlutterTts get _engine => _tts ??= FlutterTts();

  Future<void> _ensureSetup() => _setup ??= _doSetup();

  Future<void> _doSetup() async {
    final tts = _engine;
    // speak() returns right away; the end is reported by the handlers.
    await tts.awaitSpeakCompletion(false);
    tts
      ..setCompletionHandler(_finish)
      ..setErrorHandler((_) => _finish());
    if (Platform.isIOS) {
      // Plays even when the ringer switch is on silent (the user pressed
      // Preview), and lowers other audio instead of stopping it.
      await tts.setSharedInstance(true);
      await tts.setIosAudioCategory(IosTextToSpeechAudioCategory.playback, [
        IosTextToSpeechAudioCategoryOptions.duckOthers,
      ], IosTextToSpeechAudioMode.voicePrompt);
    }
    await tts.setSpeechRate(_rate);
  }

  Future<List<TtsVoice>> _installedVoices() async {
    if (_voices case final cached?) return cached;
    await _ensureSetup();
    final raw = await _engine.getVoices;
    final voices = [
      if (raw is List)
        for (final v in raw) ?TtsVoice.fromMap(v),
    ];
    // An empty list may mean the engine isn't ready yet: try again later.
    if (voices.isNotEmpty) _voices = voices;
    return voices;
  }

  /// True if the phone has a voice for [languageCode] (`en`, `bn`…).
  Future<bool> hasVoiceFor(String languageCode) async {
    final voices = await _installedVoices();
    return voices.any((v) => v.language == languageCode);
  }

  /// Speaks [text] in [languageCode] with a [gender] voice. Stops anything
  /// already speaking. Completes when speaking ends, fails, times out or
  /// [stop] is called.
  Future<void> speak(
    String text, {
    required String languageCode,
    required TtsGender gender,
  }) async {
    await stop();
    final done = _current = Completer<void>();
    final tts = _engine;

    final choice = chooseVoice(
      await _installedVoices(),
      languageCode: languageCode,
      gender: gender,
      preferredRegion: PlatformDispatcher.instance.locale.countryCode,
    );
    if (!identical(_current, done)) return; // Stopped meanwhile.
    if (choice != null) {
      await tts.setVoice(choice.voice.toMap());
    } else {
      await tts.setLanguage(languageCode);
    }
    await tts.setPitch(
      choice?.genderMatched ?? false
          ? 1.0
          : gender == TtsGender.female
          ? femalePitch
          : malePitch,
    );
    if (!identical(_current, done)) return;

    final started = await tts.speak(text);
    // Android returns 0 when the engine refused the text.
    if (started == 0) _finish();
    await done.future.timeout(maxUtterance, onTimeout: () {});
    if (identical(_current, done)) _current = null;
  }

  /// Stops speaking. Safe to call when nothing is playing.
  Future<void> stop() async {
    final wasSpeaking = _current != null;
    _finish();
    if (wasSpeaking) await _engine.stop();
  }

  void _finish() {
    final done = _current;
    _current = null;
    if (done != null && !done.isCompleted) done.complete();
  }

  /// Picks the best installed voice for [languageCode] and [gender]:
  /// the right gender first, then offline over network, then
  /// [preferredRegion] (the phone's region), then the engine's order.
  /// Null if no voice speaks the language.
  @visibleForTesting
  static TtsVoiceChoice? chooseVoice(
    List<TtsVoice> voices, {
    required String languageCode,
    required TtsGender gender,
    String? preferredRegion,
  }) {
    final inLanguage = voices.where((v) => v.language == languageCode);
    if (inLanguage.isEmpty) return null;

    int score(TtsVoice v) =>
        (v.networkRequired ? 0 : 2) + (v.region == preferredRegion ? 1 : 0);
    TtsVoice best(Iterable<TtsVoice> list) =>
        list.reduce((a, b) => score(b) > score(a) ? b : a);

    final sameGender = inLanguage.where((v) => v.knownGender == gender);
    if (sameGender.isNotEmpty) {
      return (voice: best(sameGender), genderMatched: true);
    }
    // No voice of that gender: both assistants share the best voice, and
    // the pitch tells them apart. Prefer one of unknown gender, so a
    // known male voice isn't pitched up for Aria (or the reverse).
    final unknown = inLanguage.where((v) => v.knownGender == null);
    return (
      voice: best(unknown.isNotEmpty ? unknown : inLanguage),
      genderMatched: false,
    );
  }
}
