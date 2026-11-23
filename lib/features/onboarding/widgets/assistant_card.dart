import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/common/widgets/widgets.dart';
import '../../../core/constants/assets_const.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/l10n.dart';
import '../controller/assistant_controller.dart';
import '../models/assistant_option.dart';

/// One voice card on "7 Choose assistant" (29:503 / 29:520).
///
/// [AppCard] (padding 20, radius 16; selected = 2 pt `brand/primary`
/// border) → 84 [AppAssistantOrb] → name Text/Heading (18 SemiBold) →
/// description Text/Caption `text/secondary` → "Preview" pill
/// (`brand/primary-soft`, padding 12 / 6, 16 volume icon, Text/Label
/// `brand/primary`), each 10 apart.
///
/// The pill is 32 tall in Figma; its tap area is 44 (the extra 6 above and
/// below is taken from the gap and the bottom padding, so the card keeps
/// its Figma height). While previewing, the orb shows the listening wave
/// (still with Reduce motion: the orb handles that itself).
///
/// Watches only this voice's "selected" and "previewing" flags.
class AssistantCard extends ConsumerWidget {
  const AssistantCard({super.key, required this.voice});

  final AssistantVoice voice;

  /// Extra space around the 32 pill to reach the 44 tap target.
  static const _pillSlack = (AppSizes.minTap - AppSizes.previewPillHeight) / 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (selected, previewing) = ref.watch(
      assistantPickerProvider.select(
        (s) => (s.selected == voice, s.previewing == voice),
      ),
    );
    final notifier = ref.read(assistantPickerProvider.notifier);
    final c = context.colors;
    final l10n = context.l10n;
    final elder = context.isElderMode;
    final name = voice.displayName(l10n);

    return AppCard(
      selected: selected,
      onTap: () => notifier.select(voice),
      padding: const EdgeInsets.fromLTRB(
        AppSizes.assistantCardPadding,
        AppSizes.assistantCardPadding,
        AppSizes.assistantCardPadding,
        AppSizes.assistantCardPadding - _pillSlack,
      ),
      child: Column(
        mainAxisSize: .min,
        children: [
          MergeSemantics(
            child: Semantics(
              selected: selected,
              inMutuallyExclusiveGroup: true,
              button: true,
              onTap: () => notifier.select(voice),
              child: Column(
                children: [
                  ExcludeSemantics(
                    child: AppAssistantOrb(
                      voice: voice,
                      size: AppSizes.assistantOrb,
                      state: previewing
                          ? AssistantOrbState.listening
                          : AssistantOrbState.still,
                    ),
                  ),
                  const SizedBox(height: AppSizes.assistantCardGap),
                  Text(
                    name,
                    textAlign: .center,
                    style:
                        (elder
                                ? context.text.elderStrong
                                : context.text.heading)
                            .copyWith(color: c.textPrimary),
                  ),
                  const SizedBox(height: AppSizes.assistantCardGap),
                  Text(
                    voice.description(l10n),
                    textAlign: .center,
                    style:
                        (elder ? context.text.elderLabel : context.text.caption)
                            .copyWith(color: c.textSecondary),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSizes.assistantCardGap - _pillSlack),
          _PreviewButton(
            label: l10n.assistantPreview,
            semanticsLabel: l10n.assistantPreviewLabel(name),
            onTap: () => notifier.preview(voice),
          ),
        ],
      ),
    );
  }
}

/// The "Preview" pill, with a 44 pt tall tap area.
class _PreviewButton extends StatelessWidget {
  const _PreviewButton({
    required this.label,
    required this.semanticsLabel,
    required this.onTap,
  });

  final String label;
  final String semanticsLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    const shape = StadiumBorder();

    return Semantics(
      button: true,
      label: semanticsLabel,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: .opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.minTap),
          child: Center(
            child: Material(
              color: c.primarySoft,
              shape: shape,
              child: InkWell(
                onTap: onTap,
                customBorder: shape,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.previewPillPadH,
                    vertical: AppSizes.previewPillPadV,
                  ),
                  child: Row(
                    mainAxisSize: .min,
                    children: [
                      AppSvg.icon(
                        AppAssets.icons.volume,
                        size: AppSizes.previewIcon,
                        color: c.primary,
                      ),
                      const SizedBox(width: AppSizes.previewIconGap),
                      Flexible(
                        child: Text(
                          label,
                          style: context.text.label.copyWith(color: c.primary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
