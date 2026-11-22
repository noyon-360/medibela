import 'package:flutter/material.dart';

import '../../constants/assets_const.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/app_svg.dart';

/// One tab in [AppBottomNavBar].
class AppNavItem {
  const AppNavItem({required this.label, required this.icon});

  final String label;

  /// SVG asset path from `AppAssets.icons`.
  final String icon;
}

/// Main bottom navigation (Home, Medicines, Store, Orders, Account).
///
/// Figma "Bottom nav": fill `bg/card`, top border 1 `border/default`,
/// padding 10 top / 20 horizontal, items spaced between.
/// Item: 60 wide, icon 24 → 4px gap → Text/Caption (13 Regular).
/// Active: `brand/primary`. Inactive: `text/secondary`.
/// Used on: Home, Today, Medicines, Store home, Orders, Account.
///
/// Pass it to `AppScaffold(bottomBar: ...)`.
class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.items,
  });

  /// The Figma tabs, in order. Built lazily because `AppAssets.icons`
  /// paths aren't const.
  static List<AppNavItem> get defaultItems => [
    AppNavItem(label: 'Home', icon: AppAssets.icons.home),
    AppNavItem(label: 'Medicines', icon: AppAssets.icons.pill),
    AppNavItem(label: 'Store', icon: AppAssets.icons.store),
    AppNavItem(label: 'Orders', icon: AppAssets.icons.package),
    AppNavItem(label: 'Account', icon: AppAssets.icons.user),
  ];

  final int currentIndex;
  final ValueChanged<int> onTap;

  /// Defaults to [defaultItems].
  final List<AppNavItem>? items;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tabs = items ?? defaultItems;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgCard,
        border: Border(top: BorderSide(color: c.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            10,
            AppSpacing.screen,
            AppSpacing.xs,
          ),
          child: Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              for (var i = 0; i < tabs.length; i++)
                _NavButton(
                  item: tabs[i],
                  isActive: i == currentIndex,
                  onTap: () => onTap(i),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.isActive,
    required this.onTap,
  });

  final AppNavItem item;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = isActive ? c.primary : c.textSecondary;

    return Semantics(
      button: true,
      selected: isActive,
      child: GestureDetector(
        behavior: .opaque,
        onTap: onTap,
        child: SizedBox(
          width: 60,
          child: Column(
            mainAxisSize: .min,
            children: [
              AppSvg.icon(item.icon, size: 24, color: color),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                item.label,
                style: AppTextStyles.caption.copyWith(color: color),
                maxLines: 1,
                overflow: .ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
