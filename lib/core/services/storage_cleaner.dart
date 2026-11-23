import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/key_constants.dart';

/// The one place that wipes secure storage, driven by the [KeyConst]
/// groups, so a new key is cleared as soon as it joins a group and no repo
/// has to remember its own `clear()`.
///
///   logout                → [logout]     (KeyConst.userData)
///   "Delete all my data"  → [deleteAll]  (KeyConst.all)
///
/// Errors are NOT swallowed: if a delete fails, the caller must tell the
/// user their data was not fully removed instead of pretending it was.
///
/// This only clears storage. The caller then resets in-memory state, e.g.
/// `AppNav.offAll` back to the splash and a fresh `ProviderContainer`, so
/// no screen keeps showing removed data. Later, the encrypted DB and
/// scheduled alarms must be cleared from [deleteAll] as well.
class StorageCleaner {
  const StorageCleaner(this._storage);

  final FlutterSecureStorage _storage;

  /// Signs the user out on this device: removes tokens and other
  /// signed-in user data. Device settings (language, colour mode,
  /// onboarding) stay.
  Future<void> logout() => _deleteKeys(KeyConst.userData);

  /// "Delete all my data": removes every key the app writes.
  Future<void> deleteAll() => _deleteKeys(KeyConst.all);

  Future<void> _deleteKeys(List<String> keys) async {
    for (final key in keys) {
      await _storage.delete(key: key);
    }
  }
}
