import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_provider.dart';
import '../../../core/services/permission_service.dart';

/// "5 Permissions": each switch shows what the phone really allows.
///
/// `.autoDispose`: screen state. Nothing is saved here: the phone itself
/// remembers what was allowed, so the state is read from it when the
/// screen opens and again whenever the app comes back to the front (the
/// user may have changed something in Settings).
///
/// A plain [Notifier] (not `AsyncNotifier`): the rows are known at once
/// and only the switch values arrive a moment later, so a row whose value
/// hasn't loaded yet just shows a disabled "off" switch, with no spinner.
///
///   ref.watch(permissionsProvider.select((s) => s.rows))            // list
///   ref.watch(permissionsProvider.select((s) => s.isOn(p)))         // switch
///   await ref.read(permissionsProvider.notifier).toggle(p, on)      // tap
///   await ref.read(permissionsProvider.notifier).openSettings()     // dialog
final permissionsProvider =
    NotifierProvider.autoDispose<PermissionsController, PermissionsState>(
      PermissionsController.new,
    );

/// What a switch tap did. The screen shows a dialog for the two
/// "settings" results (controllers stay UI-free).
enum PermissionToggle {
  /// The phone was asked (or nothing needed doing).
  done,

  /// Nothing happened: hidden row, still loading, busy, or restricted.
  ignored,

  /// The user wants it on, but the phone won't ask again: offer Settings.
  allowInSettings,

  /// The user wants it off: an app can't take a permission back, so offer
  /// Settings.
  turnOffInSettings,
}

@immutable
class PermissionsState {
  const PermissionsState({
    required this.rows,
    this.access = const {},
    this.busy = const {},
  });

  /// Rows this phone supports, in Figma order (no Exact alarms on iOS).
  final List<AppPermission> rows;

  /// What the phone allows, per row. Missing = not loaded yet.
  final Map<AppPermission, PermissionAccess> access;

  /// Rows whose system prompt is open right now.
  final Set<AppPermission> busy;

  bool isOn(AppPermission p) => access[p] == PermissionAccess.allowed;

  /// The switch can be tapped: loaded, not mid-prompt, not restricted.
  bool canToggle(AppPermission p) {
    final a = access[p];
    return a != null && a != PermissionAccess.restricted && !busy.contains(p);
  }

  PermissionsState copyWith({
    Map<AppPermission, PermissionAccess>? access,
    Set<AppPermission>? busy,
  }) => PermissionsState(
    rows: rows,
    access: access ?? this.access,
    busy: busy ?? this.busy,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PermissionsState &&
          listEquals(other.rows, rows) &&
          mapEquals(other.access, access) &&
          setEquals(other.busy, busy);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(rows),
    Object.hashAllUnordered(
      access.entries.map((e) => Object.hash(e.key, e.value)),
    ),
    Object.hashAllUnordered(busy),
  );
}

class PermissionsController extends Notifier<PermissionsState> {
  @override
  PermissionsState build() {
    final service = ref.read(permissionServiceProvider);
    // Back from Settings (or from a system prompt): read the phone again.
    final lifecycle = AppLifecycleListener(onResume: refresh);
    ref.onDispose(lifecycle.dispose);
    final rows = [
      for (final p in AppPermission.values)
        if (service.isSupported(p)) p,
    ];
    // Runs after build returns (refresh touches `state` only after await).
    refresh();
    return PermissionsState(rows: List.unmodifiable(rows));
  }

  PermissionService get _service => ref.read(permissionServiceProvider);

  /// Reads every row from the phone. Rows with an open prompt are left
  /// alone: [toggle] sets them when the prompt closes.
  Future<void> refresh() async {
    final service = _service;
    final read = <AppPermission, PermissionAccess>{};
    for (final p in AppPermission.values) {
      if (service.isSupported(p)) read[p] = await service.status(p);
    }
    if (!ref.mounted) return;
    final next = {...state.access};
    for (final MapEntry(key: p, value: a) in read.entries) {
      if (!state.busy.contains(p)) next[p] = a;
    }
    state = state.copyWith(access: Map.unmodifiable(next));
  }

  /// A switch tap. Turning on shows the system prompt when the phone can
  /// still ask; otherwise (or when turning off) the result tells the
  /// screen to offer the phone's Settings.
  Future<PermissionToggle> toggle(AppPermission p, bool on) async {
    if (!state.rows.contains(p) || !state.canToggle(p)) {
      return PermissionToggle.ignored;
    }
    final current = state.access[p]!;
    if (!on) {
      return current == PermissionAccess.allowed
          ? PermissionToggle.turnOffInSettings
          : PermissionToggle.done;
    }
    switch (current) {
      case PermissionAccess.allowed:
        return PermissionToggle.done;
      case PermissionAccess.blockedUntilSettings:
        return PermissionToggle.allowInSettings;
      case PermissionAccess.restricted:
        return PermissionToggle.ignored;
      case PermissionAccess.notAsked:
        break;
    }

    state = state.copyWith(busy: Set.unmodifiable({...state.busy, p}));
    final answer = await _service.request(p);
    if (!ref.mounted) return PermissionToggle.done;
    state = state.copyWith(
      access: Map.unmodifiable({...state.access, p: answer}),
      busy: Set.unmodifiable({...state.busy}..remove(p)),
    );
    return PermissionToggle.done;
  }

  /// Opens MediBela's page in the phone's Settings. The switches update
  /// on their own when the user comes back ([refresh] on resume).
  Future<void> openSettings() => _service.openSettings();
}
