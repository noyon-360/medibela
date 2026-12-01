import 'package:flutter_test/flutter_test.dart';
import 'package:medibela/core/constants/key_constants.dart';

void main() {
  test('secure-storage keys are unique, snake_case', () {
    expect(KeyConst.all.toSet().length, KeyConst.all.length);
    for (final key in KeyConst.all) {
      expect(key, matches(RegExp(r'^[a-z][a-z0-9_]*$')));
    }
  });

  test('every key is in exactly one group', () {
    final settings = KeyConst.settings.toSet();
    final userData = KeyConst.userData.toSet();
    expect(settings.intersection(userData), isEmpty);
    expect(KeyConst.all.toSet(), settings.union(userData));
  });

  test('the language survives logout but not "Delete all my data"', () {
    expect(KeyConst.settings, contains(KeyConst.appLanguage));
    expect(KeyConst.userData, isNot(contains(KeyConst.appLanguage)));
    expect(KeyConst.all, contains(KeyConst.appLanguage));
  });

  test(
    'onboarding stays done after logout, not after "Delete all my data"',
    () {
      expect(KeyConst.settings, contains(KeyConst.onboardingDone));
      expect(KeyConst.userData, isNot(contains(KeyConst.onboardingDone)));
      expect(KeyConst.all, contains(KeyConst.onboardingDone));
    },
  );

  test('onboarding answers are device settings', () {
    for (final key in [
      KeyConst.userType,
      KeyConst.assistantVoice,
      KeyConst.displayName,
    ]) {
      expect(KeyConst.settings, contains(key));
      expect(KeyConst.userData, isNot(contains(key)));
      expect(KeyConst.all, contains(key));
    }
  });

  test('tokens are removed on logout', () {
    expect(
      KeyConst.userData,
      containsAll([KeyConst.accessToken, KeyConst.refreshToken]),
    );
  });
}
