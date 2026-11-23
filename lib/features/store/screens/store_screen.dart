import 'package:flutter/widgets.dart';

import '../../../core/common/widgets/widgets.dart';

/// Store home (pharmacy). Main tab in `BottomNavScreen`.
///
/// TODO(store): placeholder; build from the Figma Store frame (localised
/// text, tokens, `storeProvider`).
class StoreScreen extends StatelessWidget {
  const StoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(body: Center(child: Text('Store')));
  }
}
