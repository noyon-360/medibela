import 'package:flutter/widgets.dart';

import '../../../core/common/widgets/widgets.dart';

/// Account (profile and settings). Main tab in `BottomNavScreen`.
///
/// Named `AccountTabScreen` because onboarding already has
/// `AccountScreen` (sign-up).
///
/// TODO(account): placeholder; build from the Figma Account frame (localised
/// text, tokens, `accountProvider`).
class AccountTabScreen extends StatelessWidget {
  const AccountTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(body: Center(child: Text('Account')));
  }
}
