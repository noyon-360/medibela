import 'package:flutter/material.dart';

import '../../../core/common/widgets/widgets.dart';
import '../../../core/constants/assets_const.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';

/// MediBela logo tile: white (`bg/card`) 88 × 88 square, radius 28, with
/// the 40 px `Icon/pill` in `brand/primary`.
///
/// Figma "Splash loading" frames 86:211 / 86:221 / 86:231 (the pill starts
/// turned −35° in frame 1). Same tile as onboarding "1 Splash" (29:140).
///
/// Used on: Splash.
class SplashLogo extends StatelessWidget {
  const SplashLogo({super.key, this.pillTurns = 0, this.duration});

  /// Pill rotation in full turns (−35° = −35 / 360).
  final double pillTurns;

  /// Rotation animation time. Null = no animation.
  final Duration? duration;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return ExcludeSemantics(
      child: Container(
        width: AppSizes.splashLogo,
        height: AppSizes.splashLogo,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: c.bgCard,
          borderRadius: BorderRadius.circular(AppSizes.splashLogoRadius),
        ),
        child: AnimatedRotation(
          turns: pillTurns,
          duration: duration ?? Duration.zero,
          curve: Curves.easeOut,
          child: AppSvg.icon(
            AppAssets.icons.pill,
            size: AppSizes.splashLogoIcon,
            color: c.primary,
          ),
        ),
      ),
    );
  }
}
