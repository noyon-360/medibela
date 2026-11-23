import 'package:flutter/widgets.dart';

import '../../../core/common/widgets/widgets.dart';

/// Home. Opened by the splash (onboarding done, no new intro pages), by
/// the intro in update mode, and at the end of onboarding ("8 Account").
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
