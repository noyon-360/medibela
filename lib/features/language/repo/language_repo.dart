import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/constants/key_constants.dart';
import '../../../core/providers/core_provider.dart';
import '../models/app_language.dart';

final languageRepoProvider = Provider<LanguageRepo>(
  (ref) => LanguageRepo(ref.watch(secureStorageProvider)),
);

/// Saves the chosen app language in encrypted storage.
///
/// Only the language code is stored. Values read back are checked against
/// [AppLanguage], so a tampered or outdated value is ignored.
/// Logout keeps it; "Delete all my data" removes it through
/// `StorageCleaner.deleteAll` (the key is in `KeyConst.settings`).
class LanguageRepo {
  const LanguageRepo(this._storage);

  final FlutterSecureStorage _storage;

  /// The saved language, or null when nothing (valid) has been chosen yet.
  /// Storage errors count as "not chosen": the user just picks again.
  Future<AppLanguage?> read() async {
    try {
      return AppLanguage.fromCode(
        await _storage.read(key: KeyConst.appLanguage),
      );
    } on Exception {
      return null;
    }
  }

  Future<void> save(AppLanguage language) =>
      _storage.write(key: KeyConst.appLanguage, value: language.code);

  Future<void> clear() => _storage.delete(key: KeyConst.appLanguage);
}
