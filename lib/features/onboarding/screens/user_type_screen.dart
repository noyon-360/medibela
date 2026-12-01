import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/common/widgets/widgets.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/utils/l10n.dart';
import '../../../core/utils/navigation.dart';
import '../controller/user_type_controller.dart';
import '../models/user_type.dart';
import '../widgets/onboarding_heading.dart';
import '../widgets/user_type_card.dart';
import 'user_name_screen.dart';

/// Onboarding step 4: who will use the app. Figma "4 Who is it for"
/// (29:318).
///
/// Title → subtitle → 3 choice cards (12 apart) → fixed Continue bar.
/// "For myself" is selected at first.
///
/// State: [userTypeProvider] (autoDispose, a single enum). Each card
/// watches only its own "selected" flag; the screen itself watches
/// nothing, so a tap never rebuilds the layout. Continue saves the choice
/// (secure storage), then opens Your name (pushed, so Back returns here).
class UserTypeScreen extends ConsumerWidget {
  const UserTypeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    return AppScaffold(
      bottomBar: BottomActionBar(
        label: l10n.continueButton,
        onAsyncPressed: () => _continue(context, ref),
      ),
      body: ListView(
        padding: const EdgeInsets.only(
          top: AppSpacing.screen,
          bottom: AppSpacing.lg,
        ),
        children: [
          OnboardingHeading(title: l10n.whoTitle, subtitle: l10n.whoSubtitle),
          for (final type in UserType.values) ...[
            const SizedBox(height: AppSpacing.sm),
            UserTypeCard(type: type),
          ],
        ],
      ),
    );
  }

  Future<void> _continue(BuildContext context, WidgetRef ref) async {
    final type = ref.read(userTypeProvider);
    await ref.read(userTypeProvider.notifier).confirm();
    if (!context.mounted) return;
    AppNav.to<void>(UserNameScreen(type: type));
  }
}
