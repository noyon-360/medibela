import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medibela/core/common/widgets/app_assistant_orb.dart';
import 'package:medibela/core/constants/key_constants.dart';
import 'package:medibela/features/onboarding/controller/onboarding_controller.dart';
import 'package:medibela/features/onboarding/models/user_type.dart';
import 'package:medibela/features/onboarding/repo/onboarding_repo.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  const repo = OnboardingRepo(FlutterSecureStorage());

  test('not done until marked', () async {
    expect(await repo.isDone(), isFalse);
    await repo.markDone();
    expect(await repo.isDone(), isTrue);
  });

  test('only the exact value counts as done', () async {
    for (final value in ['TRUE', '1', 'yes', '']) {
      FlutterSecureStorage.setMockInitialValues({
        KeyConst.onboardingDone: value,
      });
      expect(await repo.isDone(), isFalse, reason: value);
    }
  });

  test('saves the user type and voice as codes and reads them back', () async {
    expect(await repo.readUserType(), isNull);
    expect(await repo.readAssistantVoice(), isNull);

    await repo.saveUserType(UserType.child);
    await repo.saveAssistantVoice(AssistantVoice.male);

    const storage = FlutterSecureStorage();
    expect(await storage.read(key: KeyConst.userType), 'child');
    expect(await storage.read(key: KeyConst.assistantVoice), 'male');
    expect(await repo.readUserType(), UserType.child);
    expect(await repo.readAssistantVoice(), AssistantVoice.male);
  });

  test('tampered values count as not chosen', () async {
    FlutterSecureStorage.setMockInitialValues({
      KeyConst.userType: 'admin',
      KeyConst.assistantVoice: '<script>',
    });
    expect(await repo.readUserType(), isNull);
    expect(await repo.readAssistantVoice(), isNull);
  });

  test('clear removes every onboarding answer, not the language', () async {
    FlutterSecureStorage.setMockInitialValues({
      KeyConst.appLanguage: 'bn',
      KeyConst.onboardingDone: 'true',
      KeyConst.userType: 'myself',
      KeyConst.assistantVoice: 'female',
    });
    await repo.clear();
    expect(await repo.isDone(), isFalse);
    expect(await repo.readUserType(), isNull);
    expect(await repo.readAssistantVoice(), isNull);
    expect(
      await const FlutterSecureStorage().read(key: KeyConst.appLanguage),
      'bn',
    );
  });

  test('start-up value defaults to not done', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(savedOnboardingDoneProvider), isFalse);
  });
}
