import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medibela/core/constants/key_constants.dart';
import 'package:medibela/core/services/storage_cleaner.dart';

void main() {
  const storage = FlutterSecureStorage();
  const cleaner = StorageCleaner(storage);

  /// Every key the app writes, each with a value.
  Map<String, String> everyKey() => {for (final key in KeyConst.all) key: 'x'};

  setUp(() => FlutterSecureStorage.setMockInitialValues(everyKey()));

  test(
    'logout removes signed-in user data and keeps device settings',
    () async {
      await cleaner.logout();

      for (final key in KeyConst.userData) {
        expect(await storage.read(key: key), isNull, reason: key);
      }
      for (final key in KeyConst.settings) {
        expect(await storage.read(key: key), 'x', reason: key);
      }
    },
  );

  test('"Delete all my data" removes every key', () async {
    await cleaner.deleteAll();

    for (final key in KeyConst.all) {
      expect(await storage.read(key: key), isNull, reason: key);
    }
  });
}
