import 'package:flutter/material.dart';

import '../../constants/assets_const.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/app_svg.dart';

enum AppBannerType {
  /// `bg/muted` + Text/Label `text/primary`, no icon.
  /// Figma "Banner/Offline": "No internet. Everything works on your phone."
  plain,

  /// `bg/muted` + info icon 16 + Text/Caption `text/secondary`.
  /// The safety footnotes: "Follow your doctor or pharmacist. This app does
  /// not give medical advice." (Medicine detail, Review, Voice assistant,
  /// Missed dose sheet, Choose assistant).
  note,

  /// `accent/offer-soft` + Text/Label `text/primary`.
  /// "Metformin running low" (Home). Orange is for offers / refills only.
  offer,

  /// `emergency/bg` + alert icon + Text/Label `emergency/text`.
  /// Error state, Emergency card.
  danger,
}

/// Inline message box.
///
/// Figma: radius 14, padding 16 / 12. See [AppBannerType] for each style.
class AppBanner extends StatelessWidget {
  const AppBanner({
    super.key,
    required this.message,
    this.type = AppBannerType.plain,
    this.icon,
    this.trailing,
  });

  /// Offline banner, with the Figma copy as default.
  const AppBanner.offline({
    super.key,
    this.message = 'No internet. Everything works on your phone.',
    this.trailing,
  }) : type = AppBannerType.plain,
       icon = null;

  /// Safety / info footnote.
  const AppBanner.note({super.key, required this.message, this.trailing})
    : type = AppBannerType.note,
      icon = null;

  final String message;
  final AppBannerType type;

  /// Overrides the type's icon (SVG path from `AppAssets.icons`).
  final String? icon;

  /// e.g. a "Retry" or "Reorder" [AppLinkButton].
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    final (
      Color bg,
      Color fg,
      String? defaultIcon,
      TextStyle style,
    ) = switch (type) {
      AppBannerType.plain => (
        c.bgMuted,
        c.textPrimary,
        null,
        AppTextStyles.label,
      ),
      AppBannerType.note => (
        c.bgMuted,
        c.textSecondary,
        AppAssets.icons.info,
        AppTextStyles.caption,
      ),
      AppBannerType.offer => (
        c.accentOfferSoft,
        c.textPrimary,
        null,
        AppTextStyles.label,
      ),
      AppBannerType.danger => (
        c.emergencyBg,
        c.emergencyText,
        AppAssets.icons.alert,
        AppTextStyles.label,
      ),
    };
    final iconPath = icon ?? defaultIcon;
    final iconSize = type == AppBannerType.note ? 16.0 : 20.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(color: bg, borderRadius: AppRadius.cardRadius),
      child: Row(
        crossAxisAlignment: .start,
        children: [
          if (iconPath != null) ...[
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: AppSvg.icon(iconPath, size: iconSize, color: fg),
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
          Expanded(
            child: Text(message, style: style.copyWith(color: fg)),
          ),
          if (trailing != null) ...[
            const SizedBox(width: AppSpacing.xs),
            trailing!,
          ],
        ],
      ),
    );
  }
}
