import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/common/widgets/widgets.dart';

/// Gallery demo state. `.autoDispose`: it lives only while the gallery
/// screen is open, and resets when you come back.
///
///   // rebuild only when `step` changes:
///   final step = ref.watch(widgetGalleryProvider.select((s) => s.step));
///   // call an action (in callbacks, never in build):
///   ref.read(widgetGalleryProvider.notifier).setStep(2);
final widgetGalleryProvider =
    NotifierProvider.autoDispose<WidgetGalleryController, WidgetGalleryState>(
      WidgetGalleryController.new,
    );

@immutable
class WidgetGalleryState {
  const WidgetGalleryState({
    this.navIndex = 0,
    this.frequency = 0,
    this.category = 1,
    this.introPage = 0,
    this.step = 2,
    this.refill = true,
    this.quietHours = false,
    this.pageLoading = false,
    this.upload = 0.1,
    this.uploadOffline = false,
    this.language = 'English',
    this.voice = AssistantVoice.female,
    this.orbState = AssistantOrbState.listening,
  });

  final int navIndex;
  final int frequency;
  final int category;
  final int introPage;
  final int step;
  final bool refill;
  final bool quietHours;
  final bool pageLoading;

  /// 0.0 – 1.0, the (fake) upload progress.
  final double upload;
  final bool uploadOffline;
  final String language;
  final AssistantVoice voice;
  final AssistantOrbState orbState;

  WidgetGalleryState copyWith({
    int? navIndex,
    int? frequency,
    int? category,
    int? introPage,
    int? step,
    bool? refill,
    bool? quietHours,
    bool? pageLoading,
    double? upload,
    bool? uploadOffline,
    String? language,
    AssistantVoice? voice,
    AssistantOrbState? orbState,
  }) {
    return WidgetGalleryState(
      navIndex: navIndex ?? this.navIndex,
      frequency: frequency ?? this.frequency,
      category: category ?? this.category,
      introPage: introPage ?? this.introPage,
      step: step ?? this.step,
      refill: refill ?? this.refill,
      quietHours: quietHours ?? this.quietHours,
      pageLoading: pageLoading ?? this.pageLoading,
      upload: upload ?? this.upload,
      uploadOffline: uploadOffline ?? this.uploadOffline,
      language: language ?? this.language,
      voice: voice ?? this.voice,
      orbState: orbState ?? this.orbState,
    );
  }

  // Value equality: an update that changes nothing doesn't notify anyone.
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WidgetGalleryState &&
          other.navIndex == navIndex &&
          other.frequency == frequency &&
          other.category == category &&
          other.introPage == introPage &&
          other.step == step &&
          other.refill == refill &&
          other.quietHours == quietHours &&
          other.pageLoading == pageLoading &&
          other.upload == upload &&
          other.uploadOffline == uploadOffline &&
          other.language == language &&
          other.voice == voice &&
          other.orbState == orbState;

  @override
  int get hashCode => Object.hash(
    navIndex,
    frequency,
    category,
    introPage,
    step,
    refill,
    quietHours,
    pageLoading,
    upload,
    uploadOffline,
    language,
    voice,
    orbState,
  );
}

class WidgetGalleryController extends Notifier<WidgetGalleryState> {
  Timer? _uploadTimer;

  @override
  WidgetGalleryState build() {
    // Runs when the provider is disposed (screen closed).
    ref.onDispose(() => _uploadTimer?.cancel());
    return const WidgetGalleryState();
  }

  void setNavIndex(int index) => state = state.copyWith(navIndex: index);
  void setFrequency(int index) => state = state.copyWith(frequency: index);
  void setCategory(int index) => state = state.copyWith(category: index);
  void setStep(int step) => state = state.copyWith(step: step);
  void setRefill(bool on) => state = state.copyWith(refill: on);
  void setQuietHours(bool on) => state = state.copyWith(quietHours: on);
  void setVoice(AssistantVoice voice) => state = state.copyWith(voice: voice);
  void setOrbState(AssistantOrbState s) => state = state.copyWith(orbState: s);

  void nextIntroPage() =>
      state = state.copyWith(introPage: (state.introPage + 1) % 3);

  void toggleLanguage() => state = state.copyWith(
    language: state.language == 'English' ? 'বাংলা' : 'English',
  );

  void toggleOffline() =>
      state = state.copyWith(uploadOffline: !state.uploadOffline);

  /// Fake "real" progress: jumps by uneven steps like a real upload, and
  /// pauses while offline. The screen shows "uploaded" via `ref.listen`.
  void startUpload() {
    _uploadTimer?.cancel();
    state = state.copyWith(upload: 0);
    _uploadTimer = Timer.periodic(const Duration(milliseconds: 600), (t) {
      if (state.uploadOffline) return;
      final next = (state.upload + [0.07, 0.15, 0.1, 0.22][t.tick % 4]).clamp(
        0.0,
        1.0,
      );
      state = state.copyWith(upload: next);
      if (next >= 1) t.cancel();
    });
  }

  void cancelUpload() {
    _uploadTimer?.cancel();
    state = state.copyWith(upload: 0);
  }

  /// Shows the AppScaffold page loader while [work] runs.
  Future<void> withPageLoader(Future<void> Function() work) async {
    state = state.copyWith(pageLoading: true);
    try {
      await work();
    } finally {
      // The screen may have closed meanwhile (provider disposed).
      if (ref.mounted) state = state.copyWith(pageLoading: false);
    }
  }
}
