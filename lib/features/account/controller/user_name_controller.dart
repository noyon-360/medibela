import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repo/profile_repo.dart';

/// The name saved on this device, read by [AppInitializer] before the
/// first frame and passed in with an override (like `savedLanguageProvider`),
/// so Home never shows a greeting without the name first. Null = none.
///
/// It is the value at start-up only; use [userNameProvider].
final savedUserNameProvider = Provider<String?>((ref) => null);

/// The name of the person taking the medicines ("4b Your name"): the user
/// ("For myself"), or the person they care for / their child. Shown on
/// Home, in reminders ("Time for your medicine, Sarah" / "Time for Mum's
/// medicine") and in Account. Null = no name saved; show the text without
/// a name.
///
/// App-wide and long-lived, so NOT autoDispose. The state is a single
/// value, so no State class is needed (like `themeModeProvider`).
///
///   ref.watch(userNameProvider)                          // show it
///   await ref.read(userNameProvider.notifier).save(name) // onboarding, Account
final userNameProvider = NotifierProvider<UserNameController, String?>(
  UserNameController.new,
);

class UserNameController extends Notifier<String?> {
  @override
  String? build() => ref.read(savedUserNameProvider);

  /// Cleans and saves [name] and shows it at once. Call only after
  /// [NameValidator.check] passed.
  ///
  /// If saving fails, the name still applies for this session; it is only
  /// missing next launch. Never blocks onboarding, never logged.
  Future<void> save(String name) async {
    final repo = ref.read(profileRepoProvider);
    state = NameValidator.clean(name);
    try {
      await repo.saveName(name);
    } on Exception {
      // Nothing to log (PII).
    }
  }

  /// Removes the name (e.g. Account → clear). "Delete all my data" goes
  /// through `StorageCleaner`, which removes the key too.
  Future<void> clear() async {
    final repo = ref.read(profileRepoProvider);
    state = null;
    try {
      await repo.clearName();
    } on Exception {
      // Nothing to log.
    }
  }
}
