import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';

/// Intro picture card: `brand/primary-soft` card, radius 28, holding the
/// page's animation ([child], an `IntroArt`).
/// Figma: 29:229 / 29:264 / 29:299 (362 × 430); animation 112:168.
///
/// [height] comes from the screen (430 on the Figma frame, smaller on
/// small phones). In High contrast the soft fill and the card colour are
/// both white, so the card gets the black `border` instead.
///
/// Decorative: hidden from screen readers (the title says the same).
class IntroHero extends StatelessWidget {
  const IntroHero({super.key, required this.height, required this.child});

  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final outlined = c.primarySoft == c.bgCard;

    return ExcludeSemantics(
      child: Container(
        height: height,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: c.primarySoft,
          borderRadius: BorderRadius.circular(AppSizes.introHeroRadius),
          border: outlined ? Border.all(color: c.border) : null,
        ),
        child: child,
      ),
    );
  }
}
