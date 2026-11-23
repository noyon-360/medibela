import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repo/auth_repo.dart';
import '../repo/onboarding_repo.dart';

/// "8 Account": the sign-up that is running now, or null when idle.
///
/// `.autoDispose`: screen state. While one method runs, the screen turns
/// the other buttons off so two sign-ups can't overlap. The button that
/// was tapped shows its own loader (`onAsyncPressed`).
///
/// The email / phone and password are NOT kept in state: the screen owns
/// the text fields and passes the values in for one call only.
///
///   ref.watch(accountProvider)                              // busy?
///   await ref.read(accountProvider.notifier).createAccount(…)
///   await ref.read(accountProvider.notifier).skip()
final accountProvider =
    NotifierProvider.autoDispose<AccountController, AuthMethod?>(
      AccountController.new,
    );

/// What happened, so the screen can navigate or show a message.
enum AccountOutcome {
  /// Signed up; onboarding is finished → Home.
  done,

  /// Sign-up isn't available in this build (stub).
  unavailable,

  /// Network / server error. Generic message, nothing logged.
  failed,

  /// Another sign-up was already running; this tap did nothing.
  ignored,
}

class AccountController extends Notifier<AuthMethod?> {
  @override
  AuthMethod? build() => null;

  /// "Create account". Call only after [AccountValidator] passed.
  Future<AccountOutcome> createAccount({
    required String identifier,
    required String password,
  }) {
    final auth = ref.read(authRepoProvider);
    return _run(
      AuthMethod.password,
      () =>
          auth.createAccount(identifier: identifier.trim(), password: password),
    );
  }

  /// "Google" / "Apple".
  Future<AccountOutcome> signInWith(AuthMethod method) {
    final auth = ref.read(authRepoProvider);
    return _run(method, () => auth.signInWith(method));
  }

  /// "Skip, use offline": onboarding is finished, no account.
  Future<AccountOutcome> skip() async {
    if (state != null) return AccountOutcome.ignored;
    await _markDone(ref.read(onboardingRepoProvider));
    return AccountOutcome.done;
  }

  Future<AccountOutcome> _run(
    AuthMethod method,
    Future<void> Function() action,
  ) async {
    if (state != null) return AccountOutcome.ignored;
    final onboarding = ref.read(onboardingRepoProvider);
    state = method;
    try {
      await action();
      await _markDone(onboarding);
      return AccountOutcome.done;
    } on AuthUnavailableException {
      return AccountOutcome.unavailable;
    } on Exception {
      return AccountOutcome.failed;
    } finally {
      if (ref.mounted) state = null;
    }
  }

  /// A storage error only means onboarding shows again next launch; it
  /// never blocks the user from reaching Home.
  static Future<void> _markDone(OnboardingRepo repo) async {
    try {
      await repo.markDone();
    } on Exception {
      // Nothing to log.
    }
  }
}

/// Why the email / phone field is not accepted.
enum IdentifierError { required, invalid }

/// Why the password field is not accepted.
enum PasswordError { required, tooShort }

/// Quick checks for the sign-up form, for feedback only (the server does
/// the real validation). Pure functions, so the rules are unit-tested and
/// the screen just maps each error to a translated message.
class AccountValidator {
  AccountValidator._();

  /// Longest email address (RFC 5321).
  static const maxIdentifierLength = 254;

  /// Password length limits (NIST 800-63B: at least 8, allow long ones).
  static const minPasswordLength = 8;
  static const maxPasswordLength = 128;

  /// One `@`, no spaces, a dot in the domain and a 2+ letter ending.
  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  /// Digits with an optional leading `+` and common separators.
  static final _phone = RegExp(r'^\+?[0-9 ()\-.]+$');

  static IdentifierError? identifier(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return IdentifierError.required;
    if (v.length > maxIdentifierLength) return IdentifierError.invalid;
    if (v.contains('@')) {
      return _email.hasMatch(v) ? null : IdentifierError.invalid;
    }
    if (!_phone.hasMatch(v)) return IdentifierError.invalid;
    // E.164: at most 15 digits; 7 is the shortest real-world number.
    final digits = v.replaceAll(RegExp(r'[^0-9]'), '').length;
    return digits >= 7 && digits <= 15 ? null : IdentifierError.invalid;
  }

  static PasswordError? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return PasswordError.required;
    if (v.length < minPasswordLength) return PasswordError.tooShort;
    return null;
  }
}
