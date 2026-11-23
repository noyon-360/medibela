import 'package:flutter/widgets.dart';

import '../../../core/common/widgets/widgets.dart';

/// Medicines (the user's medicine list). Main tab in `BottomNavScreen`.
///
/// TODO(medicines): placeholder; build from the Figma Medicines frame (localised
/// text, tokens, `medicinesProvider`).
class MedicinesScreen extends StatelessWidget {
  const MedicinesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(body: Center(child: Text('Medicines')));
  }
}
