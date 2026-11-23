import '../../../core/constants/assets_const.dart';
import '../../../core/services/permission_service.dart';
import '../../../l10n/app_localizations.dart';

/// How each [AppPermission] row looks on "5 Permissions" (29:367):
/// icon, title and subtitle. (Switch values come from the phone, see
/// `PermissionsState`.)
extension OnboardingPermission on AppPermission {
  /// Figma icons: bell / clock / camera / mic.
  String get icon => switch (this) {
    AppPermission.notifications => AppAssets.icons.bell,
    AppPermission.exactAlarms => AppAssets.icons.clock,
    AppPermission.camera => AppAssets.icons.camera,
    AppPermission.microphone => AppAssets.icons.mic,
  };

  String title(AppLocalizations l10n) => switch (this) {
    AppPermission.notifications => l10n.permissionNotificationsTitle,
    AppPermission.exactAlarms => l10n.permissionExactAlarmsTitle,
    AppPermission.camera => l10n.permissionCameraTitle,
    AppPermission.microphone => l10n.permissionMicrophoneTitle,
  };

  String body(AppLocalizations l10n) => switch (this) {
    AppPermission.notifications => l10n.permissionNotificationsBody,
    AppPermission.exactAlarms => l10n.permissionExactAlarmsBody,
    AppPermission.camera => l10n.permissionCameraBody,
    AppPermission.microphone => l10n.permissionMicrophoneBody,
  };
}
