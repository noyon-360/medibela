import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/constants/key_constants.dart';
import '../../../core/providers/core_provider.dart';

final profileRepoProvider = Provider<ProfileRepo>(
  (ref) => ProfileRepo(ref.watch(secureStorageProvider)),
);

/// Saves the local profile in encrypted storage. Today: the name the app
/// calls the user ([KeyConst.displayName], onboarding "4b Your name").
///
/// The key is in `KeyConst.settings`: kept on logout (it belongs to the
/// person holding the phone, not the API account), removed by "Delete all
/// my data".
///
/// Names are cleaned with [NameValidator.clean] when saved and checked
/// again when read, so a tampered or corrupt value counts as "no name".
/// Read errors count as "no name" too. Nothing here is ever logged.
class ProfileRepo {
  const ProfileRepo(this._storage);

  final FlutterSecureStorage _storage;

  /// The saved name, or null when none (valid) is saved.
  Future<String?> readName() async {
    try {
      final name = NameValidator.clean(
        await _storage.read(key: KeyConst.displayName),
      );
      return NameValidator.check(name) == null ? name : null;
    } on Exception {
      return null;
    }
  }

  /// Saves [name], cleaned. Call only after [NameValidator.check] passed.
  Future<void> saveName(String name) => _storage.write(
    key: KeyConst.displayName,
    value: NameValidator.clean(name),
  );

  Future<void> clearName() => _storage.delete(key: KeyConst.displayName);
}

/// Why a name is not accepted.
enum NameError { required, invalid }

/// Clean-up and checks for the user's name. Pure functions, so the rules
/// are unit-tested and the screen maps each error to a translated message.
///
/// Any script is allowed (Latin, Bangla, Arabic, Devanagari…): letters
/// (`\p{L}`) and combining marks (`\p{M}`, the vowel signs Bangla and Hindi
/// need), plus spaces and `-` `'` `\u2019` `.` between parts ("Mary-Jane",
/// "O'Neil", "Md."). At least one letter.
class NameValidator {
  NameValidator._();

  /// Longest name accepted (characters, after clean-up). Long enough for
  /// any first name, short enough for the Home header.
  static const maxLength = 40;

  /// Also allows ZWNJ / ZWJ (U+200C / U+200D): Bangla, Hindi and Arabic
  /// spellings need them to join or split letters.
  static final _allowed = RegExp(
    r"^[\p{L}\p{M} .'\u2019\-\u200C\u200D]+$",
    unicode: true,
  );
  static final _letter = RegExp(r'\p{L}', unicode: true);

  /// Control characters, bidi marks / overrides / isolates (they could flip
  /// the greeting around) and the BOM. Not ZWNJ / ZWJ (see [_allowed]).
  static final _control = RegExp(
    r'[\p{Cc}\u200E\u200F\u202A-\u202E\u2066-\u2069\uFEFF]',
    unicode: true,
  );
  static final _spaces = RegExp(r'\s+');

  /// Trims, merges spaces, and removes control and format characters.
  /// Null → ''.
  static String clean(String? value) =>
      (value ?? '').replaceAll(_control, '').replaceAll(_spaces, ' ').trim();

  /// Checks a raw input (it is cleaned first).
  static NameError? check(String? value) {
    final v = clean(value);
    if (v.isEmpty) return NameError.required;
    if (v.runes.length > maxLength) return NameError.invalid;
    if (!_allowed.hasMatch(v) || !_letter.hasMatch(v)) {
      return NameError.invalid;
    }
    return null;
  }
}
