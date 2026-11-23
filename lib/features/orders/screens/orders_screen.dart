import 'package:flutter/widgets.dart';

import '../../../core/common/widgets/widgets.dart';

/// Orders (pharmacy order history). Main tab in `BottomNavScreen`.
///
/// TODO(orders): placeholder; build from the Figma Orders frame (localised
/// text, tokens, `ordersProvider`).
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(body: Center(child: Text('Orders')));
  }
}
