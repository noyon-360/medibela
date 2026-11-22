import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// App-wide services. Plain `Provider`s (no global singletons), so tests can
/// override them.

/// Encrypted key-value storage: Keychain on iOS, Keystore-backed
/// AES-GCM (RSA-OAEP wrapped key) on Android (flutter_secure_storage 10+).
/// Use it for tokens, settings and anything health-related; never
/// SharedPreferences. Keys come from `KeyConst`
/// (`core/constants/key_constants.dart`), never string literals.
///
/// Note (iOS): Keychain items survive an app uninstall. Fine for the
/// language today; before storing tokens or health data, add a
/// "first run after install" check that clears old Keychain items.
final secureStorageProvider = Provider<FlutterSecureStorage>(
  (ref) => createSecureStorage(),
);

/// The storage configuration, shared by [secureStorageProvider] and
/// [AppInitializer] (which reads saved settings before the container exists).
FlutterSecureStorage createSecureStorage() => const FlutterSecureStorage(
  // Readable after the first unlock since restart, so background launches
  // (e.g. a dose alarm on a locked phone) can still read settings. Never
  // leaves this device through iCloud Keychain sync or backups. Use a
  // stricter option for tokens / health data when they arrive.
  iOptions: IOSOptions(
    accessibility: KeychainAccessibility.first_unlock_this_device,
  ),
);
