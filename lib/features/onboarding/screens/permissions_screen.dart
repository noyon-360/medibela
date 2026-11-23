import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/common/widgets/widgets.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/utils/l10n.dart';
import '../../../core/utils/navigation.dart';
import '../controller/permissions_controller.dart';
import '../widgets/onboarding_heading.dart';
import '../widgets/permission_tile.dart';
import 'safety_note_screen.dart';

/// Onboarding step 5: permissions. Figma "5 Permissions" (29:367).
///
/// Title → subtitle → card of 4 switch rows → fixed bar with one
/// "Continue" button. Exact alarms is Android-only, so iOS shows 3 rows.
///
/// Each switch shows what the phone really allows and asks for its own
/// permission when turned on ([PermissionTile]). So "Continue" asks for
/// nothing: it only opens the Safety note. (Changed from Figma's "Allow and
/// continue" + "Not now" at the user's request.)
///
/// State: [permissionsProvider] (autoDispose). The list watches only the
/// row list (it never changes while the screen is open); each row watches
/// its own switch.
class PermissionsScreen extends ConsumerWidget {
  const PermissionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final rows = ref.watch(permissionsProvider.select((s) => s.rows));

    return AppScaffold(
      bottomBar: BottomActionBar(
        child: AppPrimaryButton(
          label: l10n.continueButton,
          onSimplePressed: _next,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(
          top: AppSpacing.screen,
          bottom: AppSpacing.lg,
        ),
        children: [
          OnboardingHeading(
            title: l10n.permissionsTitle,
            subtitle: l10n.permissionsSubtitle,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppCardGroup(
            children: [for (final p in rows) PermissionTile(permission: p)],
          ),
        ],
      ),
    );
  }

  static void _next() => AppNav.to<void>(const SafetyNoteScreen());
}
