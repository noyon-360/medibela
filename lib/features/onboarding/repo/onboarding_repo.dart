import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/constants/key_constants.dart';
import '../../../core/providers/core_provider.dart';

final onboardingRepoProvider = Provider<OnboardingRepo>(
  (ref) => OnboardingRepo(ref.watch(secureStorageProvider)),
);

/// Remembers whether this device has finished every onboarding step
/// (Language → Intro → … → Account).
///
/// Stored in encrypted storage under [KeyConst.onboardingDone] (settings
/// group: kept on logout, removed by "Delete all my data", which restarts
/// onboarding). Only the exact value `'true'` counts; anything else, or a
/// storage error, means "not done", so the user just sees onboarding again.
///
/// TODO(onboarding): call [markDone] on the last step ("8 Account", 29:546)
/// when it's built. Until then nothing marks onboarding as done.
class OnboardingRepo {
  const OnboardingRepo(this._storage);

  final FlutterSecureStorage _storage;

  static const _done = 'true';

  Future<bool> isDone() async {
    try {
      return await _storage.read(key: KeyConst.onboardingDone) == _done;
    } on Exception {
      return false;
    }
  }

  Future<void> markDone() =>
      _storage.write(key: KeyConst.onboardingDone, value: _done);

  Future<void> clear() => _storage.delete(key: KeyConst.onboardingDone);
}
