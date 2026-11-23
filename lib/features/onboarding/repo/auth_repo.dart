import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How the user signs up on "8 Account" (29:546).
enum AuthMethod { password, google, apple }

/// Sign-up is not available in this build (no backend yet).
class AuthUnavailableException implements Exception {
  const AuthUnavailableException();
}

/// Creating an account. The real version will call the MediBela API over
/// HTTPS, keep tokens only in secure storage (`KeyConst.authToken` /
/// `refreshToken`, userData group) and never log the password or the
/// email / phone. The server does all real validation; the app's checks
/// are only for quick feedback.
///
/// TODO(auth): replace [StubAuthRepo] when the API exists; Google / Apple
/// also need `google_sign_in` / `sign_in_with_apple` and console setup.
/// Move this to its own `features/auth/` when login screens arrive.
abstract interface class AuthRepo {
  /// [identifier] is an email or phone number, already trimmed.
  /// Throws [AuthUnavailableException] while sign-up isn't available.
  Future<void> createAccount({
    required String identifier,
    required String password,
  });

  /// Google or Apple sign-in. Throws [AuthUnavailableException] while
  /// it isn't available.
  Future<void> signInWith(AuthMethod method);
}

final authRepoProvider = Provider<AuthRepo>((ref) => const StubAuthRepo());

/// Placeholder until the API exists: every call says "not available yet".
/// It never stores or sends what the user typed.
class StubAuthRepo implements AuthRepo {
  const StubAuthRepo();

  @override
  Future<void> createAccount({
    required String identifier,
    required String password,
  }) async => throw const AuthUnavailableException();

  @override
  Future<void> signInWith(AuthMethod method) async =>
      throw const AuthUnavailableException();
}
