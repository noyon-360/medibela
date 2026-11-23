import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

/// The OS permissions MediBela asks for. Figma "5 Permissions" (29:367)
/// lists them in this order.
///
/// Ask only when needed (CLAUDE.md §5): each switch on the Permissions
/// screen asks for its own permission when the user turns it on.
enum AppPermission {
  /// Dose alerts. Android 13+ runtime permission; iOS asks once.
  notifications,

  /// Alarms that ring on the minute. Android 12+ only (opens the system
  /// "Alarms & reminders" page); iOS has no such permission.
  exactAlarms,

  /// Scanning medicine packs and prescriptions.
  camera,

  /// Talking to the voice assistant.
  microphone,
}

/// What the phone currently allows for one [AppPermission].
///
/// Our own enum, so screens and controllers never depend on the plugin's
/// `PermissionStatus`.
enum PermissionAccess {
  /// Not decided yet (or Android's first "no"): the system prompt can
  /// still be shown.
  notAsked,

  /// Allowed (limited / provisional access counts as allowed).
  allowed,

  /// Denied for good (iOS after one "no", Android after two). The system
  /// prompt won't appear again: only the phone's Settings can change it.
  blockedUntilSettings,

  /// Blocked by parental controls / device policy. The user can't change it.
  restricted,
}

/// Wraps `permission_handler` so screens and controllers never touch the
/// plugin directly, and tests can replace it (`permissionServiceProvider`
/// in `core_provider.dart`).
///
/// An app can't take back a permission it was given: only the user can,
/// in the phone's Settings ([openSettings]).
class PermissionService {
  const PermissionService();

  /// Whether this phone has the permission at all. Exact alarms exist on
  /// Android only, so the row is hidden on iOS.
  bool isSupported(AppPermission permission) => switch (permission) {
    AppPermission.exactAlarms =>
      defaultTargetPlatform == TargetPlatform.android,
    _ => true,
  };

  /// Reads the current answer without showing anything. Plugin errors
  /// count as [PermissionAccess.notAsked].
  Future<PermissionAccess> status(AppPermission permission) async {
    if (!isSupported(permission)) return PermissionAccess.restricted;
    try {
      return _map(await _plugin(permission).status);
    } on Exception {
      return PermissionAccess.notAsked;
    }
  }

  /// Shows the system prompt (or the settings page for exact alarms) and
  /// returns the answer. Plugin errors count as
  /// [PermissionAccess.notAsked]: the user can try again, onboarding never
  /// gets stuck.
  Future<PermissionAccess> request(AppPermission permission) async {
    if (!isSupported(permission)) return PermissionAccess.restricted;
    try {
      return _map(await _plugin(permission).request());
    } on Exception {
      return PermissionAccess.notAsked;
    }
  }

  /// Opens MediBela's page in the phone's Settings. Returns false when the
  /// page couldn't be opened.
  Future<bool> openSettings() async {
    try {
      return await openAppSettings();
    } on Exception {
      return false;
    }
  }

  static PermissionAccess _map(PermissionStatus status) => switch (status) {
    PermissionStatus.granted ||
    PermissionStatus.limited ||
    PermissionStatus.provisional => PermissionAccess.allowed,
    PermissionStatus.permanentlyDenied => PermissionAccess.blockedUntilSettings,
    PermissionStatus.restricted => PermissionAccess.restricted,
    PermissionStatus.denied => PermissionAccess.notAsked,
  };

  static Permission _plugin(AppPermission permission) => switch (permission) {
    AppPermission.notifications => Permission.notification,
    AppPermission.exactAlarms => Permission.scheduleExactAlarm,
    AppPermission.camera => Permission.camera,
    AppPermission.microphone => Permission.microphone,
  };
}
