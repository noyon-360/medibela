import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/common/widgets/app_assistant_orb.dart';
import '../../../core/constants/key_constants.dart';
import '../../../core/providers/core_provider.dart';
import '../models/assistant_option.dart';
import '../models/user_type.dart';

final onboardingRepoProvider = Provider<OnboardingRepo>(
  (ref) => OnboardingRepo(ref.watch(secureStorageProvider)),
);

/// Saves the onboarding answers in encrypted storage:
/// - whether every step is finished ([KeyConst.onboardingDone]),
/// - who the app is for ([KeyConst.userType], "4 Who is it for"),
/// - the voice assistant ([KeyConst.assistantVoice], "7 Choose assistant").
///
/// All three are in the settings group: kept on logout, removed by "Delete
/// all my data", which restarts onboarding.
///
/// Only codes are stored, never labels. Values read back are checked
/// against their enum, so a tampered or outdated value counts as "not
/// chosen". Read errors count as "not chosen" too: the user just sees the
/// step again.
class OnboardingRepo {
  const OnboardingRepo(this._storage);

  final FlutterSecureStorage _storage;

  static const _done = 'true';

  /// The keys this repo owns (all in `KeyConst.settings`).
  static const _keys = [
    KeyConst.onboardingDone,
    KeyConst.userType,
    KeyConst.assistantVoice,
  ];

  // ---------------------------------------------------------------------------
  // Finished ("8 Account": Skip, use offline / account created)
  // ---------------------------------------------------------------------------

  /// Only the exact value `'true'` counts.
  Future<bool> isDone() async => await _read(KeyConst.onboardingDone) == _done;

  Future<void> markDone() =>
      _storage.write(key: KeyConst.onboardingDone, value: _done);

  // ---------------------------------------------------------------------------
  // Who is it for
  // ---------------------------------------------------------------------------

  Future<UserType?> readUserType() async =>
      UserType.fromCode(await _read(KeyConst.userType));

  Future<void> saveUserType(UserType type) =>
      _storage.write(key: KeyConst.userType, value: type.code);

  // ---------------------------------------------------------------------------
  // Voice assistant
  // ---------------------------------------------------------------------------

  Future<AssistantVoice?> readAssistantVoice() async =>
      AssistantOption.fromCode(await _read(KeyConst.assistantVoice));

  Future<void> saveAssistantVoice(AssistantVoice voice) =>
      _storage.write(key: KeyConst.assistantVoice, value: voice.code);

  // ---------------------------------------------------------------------------

  /// Removes every onboarding answer (restart onboarding). The language,
  /// colour mode and seen intro pages stay; "Delete all my data" is
  /// `StorageCleaner.deleteAll`, not this.
  Future<void> clear() async {
    for (final key in _keys) {
      await _storage.delete(key: key);
    }
  }

  Future<String?> _read(String key) async {
    try {
      return await _storage.read(key: key);
    } on Exception {
      return null;
    }
  }
}
