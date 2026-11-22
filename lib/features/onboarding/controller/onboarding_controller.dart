import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether onboarding was already finished on this device, read by
/// [AppInitializer] before the first frame and passed in with an override
/// (like `savedLanguageProvider`). False = not finished: the splash opens
/// the Language screen (saved language preselected) and onboarding runs
/// again from there.
///
/// It is the value at start-up only. App-wide, so not autoDispose.
final savedOnboardingDoneProvider = Provider<bool>((ref) => false);
