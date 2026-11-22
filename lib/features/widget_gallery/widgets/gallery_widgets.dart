import 'package:flutter/material.dart';

import '../../../core/common/widgets/widgets.dart';
import '../../../core/constants/assets_const.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/navigation.dart';

/// Demo-only building blocks for the widget gallery.

/// Big group title between demo sections.
class GallerySection extends StatelessWidget {
  const GallerySection(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl, bottom: AppSpacing.xs),
      child: Text(
        title,
        style: AppTextStyles.title.copyWith(color: context.colors.primary),
      ),
    );
  }
}

/// One widget demo: widget name, "Used on" screens, then the widget.
class GalleryDemo extends StatelessWidget {
  const GalleryDemo({
    super.key,
    required this.name,
    required this.usedOn,
    required this.child,
  });

  final String name;
  final String usedOn;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          Text(
            name,
            style: AppTextStyles.bodyStrong.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: 2),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Used on: ',
                  style: AppTextStyles.caption.copyWith(
                    color: c.primary,
                    fontWeight: .w600,
                  ),
                ),
                TextSpan(text: usedOn),
              ],
            ),
            style: AppTextStyles.caption.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    );
  }
}

class GalleryNote extends StatelessWidget {
  const GalleryNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => AppBanner.note(message: text);
}

class VoiceChoiceCard extends StatelessWidget {
  const VoiceChoiceCard({
    super.key,
    required this.voice,
    required this.title,
    required this.subtitle,
    this.selected = false,
  });

  final AssistantVoice voice;

  /// The selected voice "speaks" (listening wave + ring); the other is still.
  final bool selected;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      children: [
        AppAssistantOrb(
          voice: voice,
          state: selected
              ? AssistantOrbState.listening
              : AssistantOrbState.still,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(title, style: AppTextStyles.bodyStrong),
        Text(
          subtitle,
          style: AppTextStyles.caption.copyWith(color: c.textSecondary),
        ),
      ],
    );
  }
}

/// Recreates the Figma "Missed dose sheet" with the shared widgets.
class MissedDoseSheet extends StatelessWidget {
  const MissedDoseSheet({super.key, required this.onDone});

  final ValueChanged<String> onDone;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    void close(String msg) {
      AppNav.back();
      onDone(msg);
    }

    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      children: [
        AppListTile(
          title: 'You missed a dose',
          subtitle: 'Metformin 500 mg · due 8:00 AM',
          leading: AppIconTile(
            icon: AppAssets.icons.alert,
            color: c.emergencyBg,
            iconColor: c.statusMissed,
          ),
        ),
        const AppBanner.note(
          message:
              'Do not double up. Ask your doctor or pharmacist what to '
              'do for this medicine.',
        ),
        const SizedBox(height: AppSpacing.md),
        AppPrimaryButton(
          label: 'I took it now',
          onAsyncPressed: () async {
            await Future.delayed(const Duration(milliseconds: 900));
            close('Dose recorded');
          },
        ),
        const SizedBox(height: AppSpacing.sm),
        AppOutlineButton(
          label: 'Skip this dose',
          onSimplePressed: () => close('Skipped'),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppSecondaryButton(
          label: 'Call my pharmacist',
          icon: AppAssets.icons.phone,
          onSimplePressed: () => close('Calling…'),
        ),
      ],
    );
  }
}
