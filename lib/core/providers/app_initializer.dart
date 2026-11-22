import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Bootstraps everything the app needs before [runApp] and hands back the
/// [ProviderContainer] that `main` passes to [UncontrolledProviderScope].
///
/// Today: Flutter bindings only. Later this is where async start-up work
/// goes, so it's finished before the first screen builds: encrypted local
/// storage, the medicine database, notification / alarm scheduling, and
/// restoring saved settings (e.g. the colour mode).
class AppInitializer {
  const AppInitializer._();

  static Future<ProviderContainer> initializeApp() async {
    WidgetsFlutterBinding.ensureInitialized();

    final container = ProviderContainer();
    // e.g. await container.read(localDbProvider).open();

    return container;
  }
}
