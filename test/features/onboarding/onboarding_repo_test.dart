import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medibela/core/constants/key_constants.dart';
import 'package:medibela/features/onboarding/controller/onboarding_controller.dart';
import 'package:medibela/features/onboarding/repo/onboarding_repo.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('not done until marked, and clear resets it', () async {
    const repo = OnboardingRepo(FlutterSecureStorage());
    expect(await repo.isDone(), isFalse);
    await repo.markDone();
    expect(await repo.isDone(), isTrue);
    await repo.clear();
    expect(await repo.isDone(), isFalse);
  });

  test('only the exact value counts as done', () async {
    for (final value in ['TRUE', '1', 'yes', '']) {
      FlutterSecureStorage.setMockInitialValues({
        KeyConst.onboardingDone: value,
      });
      expect(
        await const OnboardingRepo(FlutterSecureStorage()).isDone(),
        isFalse,
        reason: value,
      );
    }
  });

  test('start-up value defaults to not done', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(savedOnboardingDoneProvider), isFalse);
  });
}
