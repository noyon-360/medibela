import 'package:flutter/material.dart';

import '../../../core/common/widgets/widgets.dart';
import '../../../core/constants/assets_const.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/l10n.dart';
import '../../../core/utils/navigation.dart';
import 'assistant_screen.dart';

/// Onboarding step 6: the safety note. Figma "6 Safety note" (29:438).
///
/// Centred: 96 `brand/primary-soft` badge (radius 32, 44 shield) → title →
/// body → card of 3 privacy points (22 icon, 12 gap) → fixed
/// "I understand" bar. Items are 16 apart.
///
/// The body is mandatory safety copy (CLAUDE.md §2, Handoff notes →
/// Safety and legal): no medical advice, no diagnosis, "Always follow your
/// doctor or pharmacist". Keep it word for word.
///
/// No state, so a plain [StatelessWidget].
class SafetyNoteScreen extends StatelessWidget {
  const SafetyNoteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final elder = context.isElderMode;

    return AppScaffold(
      bottomBar: BottomActionBar(
        label: l10n.safetyUnderstand,
        onSimplePressed: () => AppNav.to<void>(const AssistantScreen()),
      ),
      body: ListView(
        padding: const EdgeInsets.only(
          top: AppSpacing.screen,
          bottom: AppSpacing.lg,
        ),
        children: [
          Center(
            child: Container(
              width: AppSizes.safetyBadge,
              height: AppSizes.safetyBadge,
              alignment: .center,
              decoration: BoxDecoration(
                color: c.primarySoft,
                borderRadius: BorderRadius.circular(AppSizes.safetyBadgeRadius),
              ),
              child: AppSvg.icon(
                AppAssets.icons.shield,
                size: AppSizes.safetyBadgeIcon,
                color: c.primary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Semantics(
            header: true,
            child: Text(
              l10n.safetyTitle,
              textAlign: .center,
              style: elder ? context.text.elderTitle : context.text.title,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.safetyBodyInset,
            ),
            child: Text(
              l10n.safetyBody,
              textAlign: .center,
              style: (elder ? context.text.elderBody : context.text.body)
                  .copyWith(color: c.textSecondary),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: .stretch,
              children: [
                _Point(icon: AppAssets.icons.lock, text: l10n.safetyLocalData),
                const SizedBox(height: AppSpacing.sm),
                _Point(icon: AppAssets.icons.wifiOff, text: l10n.safetyOffline),
                const SizedBox(height: AppSpacing.sm),
                _Point(icon: AppAssets.icons.users, text: l10n.safetySharing),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One privacy point: 22 `brand/primary` icon → 12 gap → Text/Body
/// `text/primary`.
class _Point extends StatelessWidget {
  const _Point({required this.icon, required this.text});

  final String icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final elder = context.isElderMode;

    return Row(
      children: [
        AppSvg.icon(icon, size: AppSizes.safetyPointIcon, color: c.primary),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: (elder ? context.text.elderBody : context.text.body)
                .copyWith(color: c.textPrimary),
          ),
        ),
      ],
    );
  }
}
