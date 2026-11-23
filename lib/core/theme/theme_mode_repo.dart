import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/key_constants.dart';
import '../providers/core_provider.dart';
import 'app_theme.dart';

final themeModeRepoProvider = Provider<ThemeModeRepo>(
  (ref) => ThemeModeRepo(ref.watch(secureStorageProvider)),
);

/// Saves the colour mode (Standard / Elder / High contrast) in encrypted
/// storage ([KeyConst.colourMode], settings group: kept on logout, removed
/// by "Delete all my data").
///
/// Only a fixed code is stored. Values read back are checked against
/// [AppThemeMode], so a tampered or outdated value counts as "not chosen"
/// (Standard). Read errors count as "not chosen" too.
class ThemeModeRepo {
  const ThemeModeRepo(this._storage);

  final FlutterSecureStorage _storage;

  /// Stable storage codes. Never use `enum.name`: renaming a value in code
  /// must not lose the user's saved choice.
  static const _codes = {
    AppThemeMode.standard: 'standard',
    AppThemeMode.elder: 'elder',
    AppThemeMode.highContrast: 'high_contrast',
  };

  /// The saved mode, or null when nothing (valid) has been saved.
  Future<AppThemeMode?> read() async {
    try {
      final code = await _storage.read(key: KeyConst.colourMode);
      for (final entry in _codes.entries) {
        if (entry.value == code) return entry.key;
      }
      return null;
    } on Exception {
      return null;
    }
  }

  Future<void> save(AppThemeMode mode) =>
      _storage.write(key: KeyConst.colourMode, value: _codes[mode]);

  Future<void> clear() => _storage.delete(key: KeyConst.colourMode);
}
