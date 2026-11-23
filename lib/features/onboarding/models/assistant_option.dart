import '../../../core/common/widgets/app_assistant_orb.dart';
import '../../../core/services/tts_service.dart';
import '../../../l10n/app_localizations.dart';

/// Onboarding "7 Choose assistant" (29:484): the two voices, Aria (female,
/// teal orb) and Rohan (male, indigo orb). [AssistantVoice] itself lives
/// with [AppAssistantOrb], which draws each voice's colour.
extension AssistantOption on AssistantVoice {
  /// Figma: Aria is selected by default.
  static const fallback = AssistantVoice.female;

  /// Value stored in secure storage ('female' / 'male').
  String get code => name;

  /// Parses a stored value. Unknown, tampered or missing → null.
  static AssistantVoice? fromCode(String? code) {
    for (final v in AssistantVoice.values) {
      if (v.code == code) return v;
    }
    return null;
  }

  String displayName(AppLocalizations l10n) => switch (this) {
    AssistantVoice.female => l10n.assistantAriaName,
    AssistantVoice.male => l10n.assistantRohanName,
  };

  String description(AppLocalizations l10n) => switch (this) {
    AssistantVoice.female => l10n.assistantAriaVoice,
    AssistantVoice.male => l10n.assistantRohanVoice,
  };

  /// The kind of speech-engine voice used for this assistant.
  TtsGender get ttsGender => switch (this) {
    AssistantVoice.female => TtsGender.female,
    AssistantVoice.male => TtsGender.male,
  };
}
