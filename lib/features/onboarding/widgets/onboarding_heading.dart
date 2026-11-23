import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';

/// Title + subtitle at the top of an onboarding step.
///
/// Figma: Text/Title (22 Bold) `text/primary` → [gap] → Text/Body (16)
/// `text/secondary`. Elder mode: Text/Elder/Title + Text/Elder/Body.
/// Used on: Who is it for, Permissions, Choose assistant, Account.
class OnboardingHeading extends StatelessWidget {
  const OnboardingHeading({
    super.key,
    required this.title,
    required this.subtitle,
    this.gap = AppSpacing.sm,
  });

  final String title;
  final String subtitle;

  /// 12 on most steps, 16 on Choose assistant.
  final double gap;

  @override
  Widget build(BuildContext context) {
    final elder = context.isElderMode;

    return Column(
      crossAxisAlignment: .stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: elder ? context.text.elderTitle : context.text.title,
          ),
        ),
        SizedBox(height: gap),
        Text(
          subtitle,
          style: (elder ? context.text.elderBody : context.text.body).copyWith(
            color: context.colors.textSecondary,
          ),
        ),
      ],
    );
  }
}
