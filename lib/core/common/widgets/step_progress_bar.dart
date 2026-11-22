import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';

/// Segmented step progress under the header.
///
/// Figma: equal segments, h4, radius 2, 6px gap. Done/current
/// `brand/primary`, upcoming `border/default`.
/// Used on: Add · Scan result (1/3), Add · Schedule (2/3), Add · Review (3/3).
class StepProgressBar extends StatelessWidget {
  const StepProgressBar({
    super.key,
    required this.totalSteps,
    required this.currentStep,
  }) : assert(currentStep >= 0 && currentStep <= totalSteps);

  final int totalSteps;

  /// Number of filled segments (1-based: step 2 of 3 → `currentStep: 2`).
  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Row(
      children: [
        for (var i = 0; i < totalSteps; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              height: 4,
              decoration: BoxDecoration(
                color: i < currentStep ? c.primary : c.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Page dots for the intro carousel.
///
/// Figma (Intro 29:240…29:314): active pill 24×8 `brand/primary`, inactive
/// dot 8×8 `border/default`, radius 4, 6px gap. Mirrors in RTL.
/// Reduce motion: the pill moves without animating.
/// Used on: Intro 1–3.
///
/// Decorative for screen readers: it announces "Page 2 of 3" through
/// [semanticsLabel] when given.
class AppPageDots extends StatelessWidget {
  const AppPageDots({
    super.key,
    required this.count,
    required this.index,
    this.semanticsLabel,
  });

  final int count;
  final int index;

  /// e.g. "Page 2 of 3". Null = hidden from screen readers.
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final duration = context.reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 250);

    final dots = Row(
      mainAxisSize: .min,
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) const SizedBox(width: AppSizes.pageDotGap),
          AnimatedContainer(
            duration: duration,
            curve: Curves.easeOut,
            width: i == index
                ? AppSizes.pageDotActiveWidth
                : AppSizes.pageDotSize,
            height: AppSizes.pageDotSize,
            decoration: BoxDecoration(
              color: i == index ? c.primary : c.border,
              borderRadius: BorderRadius.circular(AppSizes.pageDotSize / 2),
            ),
          ),
        ],
      ],
    );

    return semanticsLabel == null
        ? ExcludeSemantics(child: dots)
        : Semantics(label: semanticsLabel, excludeSemantics: true, child: dots);
  }
}
