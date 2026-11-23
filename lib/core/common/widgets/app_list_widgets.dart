import 'package:flutter/material.dart';

import '../../constants/assets_const.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/app_svg.dart';

/// White card.
///
/// Figma: fill `bg/card`, radius 16, `Elevation/Card` shadow
/// (#0E1B2C @ 6%, y 2, blur 8).
/// In High contrast mode the shadow is replaced by a 1px `border/default`
/// (black), as in "High contrast · Today".
/// Used on: almost every screen (dose rows, settings groups, info cards).
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.onTap,
    this.color,
    this.selected = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  /// Defaults to `bg/card`.
  final Color? color;

  /// Selected cards get a 2px `brand/primary` border (Who is it for,
  /// Choose assistant).
  final bool selected;

  static const _radius = BorderRadius.all(Radius.circular(AppRadius.lg));

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // High contrast uses a black border instead of a soft shadow.
    final outlined = c.border.computeLuminance() < 0.05;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: _radius,
        boxShadow: outlined ? null : AppShadows.card,
      ),
      child: Material(
        color: color ?? c.bgCard,
        shape: RoundedRectangleBorder(
          borderRadius: _radius,
          side: selected
              ? BorderSide(color: c.primary, width: 2)
              : outlined
              ? BorderSide(color: c.border)
              : BorderSide.none,
        ),
        clipBehavior: .antiAlias,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// [AppCard] that stacks rows with 1px dividers between them.
///
/// Figma: card padding 4, divider 1 `border/default` full width.
/// Used on: Account (Preferences, Data), Add · Schedule (Times,
/// Dose and stock), Medicine detail, Review, Reminders, Language list.
class AppCardGroup extends StatelessWidget {
  const AppCardGroup({super.key, required this.children});

  /// Usually [AppListTile]s.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xxs),
      child: Column(
        mainAxisSize: .min,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, color: context.colors.border),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Soft square that holds an icon.
///
/// Figma: 40×40, radius 12, fill `brand/primary-soft`, icon 20
/// `brand/primary`.
/// Used on: every list row (Account, Schedule, Medicine detail, Reminders,
/// Permissions, Add medicine options).
/// Pass [color] / [iconColor] for tinted variants, e.g. the missed-dose
/// row uses `emergency/bg` + `status/missed`.
class AppIconTile extends StatelessWidget {
  const AppIconTile({
    super.key,
    required this.icon,
    this.size = 40,
    this.iconSize = 20,
    this.color,
    this.iconColor,
  });

  /// SVG asset path from `AppAssets.icons`.
  final String icon;
  final double size;
  final double iconSize;
  final Color? color;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Container(
      width: size,
      height: size,
      alignment: .center,
      decoration: BoxDecoration(
        color: color ?? c.primarySoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: AppSvg.icon(icon, size: iconSize, color: iconColor ?? c.primary),
    );
  }
}

/// One list / settings row.
///
/// Figma: padding 16 / 14, [AppIconTile] 40 → 14px gap →
/// title Text/Body strong (16 SemiBold) `text/primary` over
/// subtitle Text/Caption (13) `text/secondary` (2px gap) →
/// trailing (chevron 20 `text/secondary` by default).
///
/// Trailing options:
///   - default: chevron when [onTap] is set
///   - [value]: right-aligned caption, e.g. "English", "8:00 AM, 8:00 PM"
///   - [trailing]: any widget, e.g. `AppSwitch`, a check icon, an "x"
///   - [showChevron] false: nothing (Language rows that aren't selected)
///
/// [padding] defaults to 16 / 14; the Language list uses 12 / 14.
///
/// Used on: Account, Language, Reminders, Voice assistant, Privacy and
/// backup, Accessibility, Permissions, Add · Schedule, Review,
/// Medicine detail, Add medicine ("Scan the pack", "Search by name" …).
class AppListTile extends StatelessWidget {
  const AppListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.leading,
    this.value,
    this.trailing,
    this.onTap,
    this.color,
    this.showChevron = true,
    this.padding = defaultPadding,
  });

  static const EdgeInsetsGeometry defaultPadding = EdgeInsets.symmetric(
    horizontal: AppSpacing.md,
    vertical: 14,
  );

  final String title;
  final String? subtitle;

  /// SVG asset path; shown inside an [AppIconTile].
  final String? icon;

  /// Replaces the icon tile (e.g. an [AppAvatar] or a medicine visual).
  final Widget? leading;

  /// Right-aligned caption text (shown before the chevron if tappable).
  final String? value;

  /// Replaces the chevron (e.g. an `AppSwitch`).
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Overrides title + icon colour (e.g. `status/missed` for
  /// "Delete all my data").
  final Color? color;

  /// Show the default chevron on a tappable row without [trailing].
  final bool showChevron;

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // Elder mode: Text/Elder/Strong (22) over Text/Elder/Label (18).
    final elder = context.isElderMode;
    final titleStyle = elder
        ? context.text.elderStrong
        : context.text.bodyStrong;
    final smallStyle = elder ? context.text.elderLabel : context.text.caption;

    final lead =
        leading ??
        (icon == null
            ? null
            : AppIconTile(
                icon: icon!,
                iconColor: color,
                color: color?.withAlpha(26),
              ));

    final trail =
        trailing ??
        (onTap == null || !showChevron
            ? null
            : AppSvg.icon(
                AppAssets.icons.chevronRight,
                size: 20,
                color: c.textSecondary,
              ));

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Padding(
        padding: padding,
        child: Row(
          children: [
            if (lead != null) ...[lead, const SizedBox(width: 14)],
            Expanded(
              child: Column(
                mainAxisSize: .min,
                crossAxisAlignment: .start,
                children: [
                  Text(
                    title,
                    style: titleStyle.copyWith(color: color ?? c.textPrimary),
                    maxLines: 1,
                    overflow: .ellipsis,
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: smallStyle.copyWith(color: c.textSecondary),
                      maxLines: 2,
                      overflow: .ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            if (value != null) ...[
              const SizedBox(width: AppSpacing.xs),
              Text(value!, style: smallStyle.copyWith(color: c.textSecondary)),
            ],
            if (trail != null) ...[const SizedBox(width: AppSpacing.sm), trail],
          ],
        ),
      ),
    );
  }
}
