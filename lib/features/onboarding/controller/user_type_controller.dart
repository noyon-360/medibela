import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_type.dart';
import '../repo/onboarding_repo.dart';

/// "4 Who is it for": the highlighted card.
///
/// `.autoDispose`: screen state, thrown away when onboarding moves on (the
/// answer itself is saved by [UserTypeController.confirm]). The state is a
/// single enum, so no State class is needed (like `themeModeProvider`).
///
///   ref.watch(userTypeProvider.select((t) => t == type))  // one card
///   ref.read(userTypeProvider.notifier).select(type)       // card tap
///   await ref.read(userTypeProvider.notifier).confirm()    // Continue
final userTypeProvider =
    NotifierProvider.autoDispose<UserTypeController, UserType>(
      UserTypeController.new,
    );

class UserTypeController extends Notifier<UserType> {
  /// Figma: "For myself" is selected at first.
  @override
  UserType build() => UserType.fallback;

  void select(UserType type) => state = type;

  /// Continue: save the choice. A storage error doesn't block onboarding;
  /// later screens fall back to "For myself".
  Future<void> confirm() async {
    final repo = ref.read(onboardingRepoProvider);
    try {
      await repo.saveUserType(state);
    } on Exception {
      // Nothing to log (no PII); the fallback is safe.
    }
  }
}
