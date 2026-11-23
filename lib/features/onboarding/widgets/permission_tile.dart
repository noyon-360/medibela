import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/common/widgets/widgets.dart';
import '../../../core/services/permission_service.dart';
import '../../../core/utils/l10n.dart';
import '../controller/permissions_controller.dart';
import '../models/onboarding_permission.dart';

/// One row on "5 Permissions" (29:388 …): [AppListTile] with a 40 icon
/// square, title over subtitle and an [AppSwitch] (48 × 28) at the end.
///
/// The switch shows what the phone really allows. Turning it on shows the
/// system prompt; when the phone won't ask again, or when turning it off
/// (an app can't take a permission back), a dialog offers the phone's
/// Settings instead.
///
/// The whole row toggles, so the tap target is the full row (the switch
/// alone is only 28 tall). Screen readers hear one "switch" with the title,
/// subtitle and on / off state.
///
/// Watches only its own row, so a tap rebuilds one row.
class PermissionTile extends ConsumerWidget {
  const PermissionTile({super.key, required this.permission});

  final AppPermission permission;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (on, enabled) = ref.watch(
      permissionsProvider.select(
        (s) => (s.isOn(permission), s.canToggle(permission)),
      ),
    );
    final l10n = context.l10n;

    return MergeSemantics(
      child: Semantics(
        toggled: on,
        enabled: enabled,
        child: AppListTile(
          icon: permission.icon,
          title: permission.title(l10n),
          subtitle: permission.body(l10n),
          showChevron: false,
          trailing: ExcludeSemantics(
            child: AppSwitch(
              value: on,
              enabled: enabled,
              onChanged: (value) => _toggle(context, ref, value),
            ),
          ),
          onTap: enabled ? () => _toggle(context, ref, !on) : null,
        ),
      ),
    );
  }

  Future<void> _toggle(BuildContext context, WidgetRef ref, bool on) async {
    final notifier = ref.read(permissionsProvider.notifier);
    final result = await notifier.toggle(permission, on);
    if (!context.mounted) return;
    final l10n = context.l10n;
    final message = switch (result) {
      PermissionToggle.allowInSettings => l10n.permissionsAllowInSettings,
      PermissionToggle.turnOffInSettings => l10n.permissionsTurnOffInSettings,
      PermissionToggle.done || PermissionToggle.ignored => null,
    };
    if (message == null) return;

    final open = await AppDialogs.confirm(
      context,
      title: l10n.permissionsSettingsTitle,
      message: message,
      confirmLabel: l10n.permissionsOpenSettings,
      cancelLabel: l10n.cancelButton,
    );
    if (open) await notifier.openSettings();
  }
}
