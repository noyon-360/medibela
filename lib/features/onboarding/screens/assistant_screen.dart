import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/common/widgets/widgets.dart';
import '../../../core/constants/assets_const.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/l10n.dart';
import '../../../core/utils/navigation.dart';
import '../controller/assistant_controller.dart';
import '../widgets/assistant_card.dart';
import '../widgets/onboarding_heading.dart';
import 'account_screen.dart';

/// Onboarding step 7: pick the voice assistant. Figma "7 Choose assistant"
/// (29:484).
///
/// Title → subtitle → Aria and Rohan cards side by side (12 apart, same
/// height) → "The assistant never gives medical advice." note → fixed
/// Continue bar. Items are 16 apart. Aria is selected at first.
///
/// State: [assistantPickerProvider] (autoDispose). Each card watches only
/// its own flags, so the screen watches nothing. Preview speaks a short
/// sample (on-device text-to-speech) while the orb listens. Continue saves
/// the voice, then opens Account.
class AssistantScreen extends ConsumerWidget {
  const AssistantScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;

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
          OnboardingHeading(
            title: l10n.assistantTitle,
            subtitle: l10n.assistantSubtitle,
            gap: AppSpacing.md,
          ),
          const SizedBox(height: AppSpacing.md),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: .stretch,
              children: [
                for (final (i, voice) in AssistantVoice.values.indexed) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.sm),
                  Expanded(child: AssistantCard(voice: voice)),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          // Mandatory safety footnote (Handoff notes → Assistant).
          Row(
            crossAxisAlignment: .start,
            children: [
              AppSvg.icon(
                AppAssets.icons.info,
                size: AppSizes.noteIcon,
                color: c.textSecondary,
              ),
              const SizedBox(width: AppSizes.noteIconGap),
              Expanded(
                child: Text(
                  l10n.assistantNoAdvice,
                  style:
                      (context.isElderMode
                              ? context.text.elderLabel
                              : context.text.caption)
                          .copyWith(color: c.textSecondary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _continue(BuildContext context, WidgetRef ref) async {
    await ref.read(assistantPickerProvider.notifier).confirm();
    if (!context.mounted) return;
    AppNav.to<void>(const AccountScreen());
  }
}
