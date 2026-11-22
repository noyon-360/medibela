import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_styles.dart';
import 'app_buttons.dart';

/// Section title with an optional "See all" link.
///
/// Figma: title Text/Heading (18 SemiBold) `text/primary`,
/// link Text/Label `brand/primary`.
/// Used on: Home ("Today · 1 of 4 taken" / "See all"), Add · Schedule
/// ("How often?", "Times", "Dose and stock"), Store home.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel = 'See all',
    this.onAction,
  });

  final String title;
  final String actionLabel;

  /// The link is hidden when null.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: AppTextStyles.heading.copyWith(
              color: context.colors.textPrimary,
            ),
            maxLines: 1,
            overflow: .ellipsis,
          ),
        ),
        if (onAction != null) ...[
          const SizedBox(width: AppSpacing.xs),
          AppLinkButton(label: actionLabel, onPressed: onAction),
        ],
      ],
    );
  }
}

/// Small uppercase group label above a card.
///
/// Figma: Text/Overline (12 SemiBold, 6% tracking), uppercase,
/// `text/secondary`.
/// Used on: Today ("MORNING", "AFTERNOON", "NIGHT"), Account
/// ("PREFERENCES", "DATA", "SUPPORT"), Reminders ("ALARM", "QUIET HOURS"),
/// Privacy and backup ("BACKUP", "CONTROL"), Accessibility ("TEXT SIZE").
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: AppTextStyles.overline.copyWith(
        color: context.colors.textSecondary,
      ),
    );
  }
}
