import 'package:flutter/widgets.dart';

import '../../../core/common/widgets/widgets.dart';

/// Home: first tab of `BottomNavScreen`, which is opened by the splash
/// (onboarding done), the intro (update mode) and "8 Account".
///
/// TODO(home): placeholder; build from the Figma Home frame (localised
/// text, tokens, `homeProvider`).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(body: Center(child: Text('Home')));
  }
}
