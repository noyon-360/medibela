import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/common/widgets/widgets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/navigation.dart';
import '../../intro/models/intro_page.dart';
import '../../intro/screens/intro_screen.dart';
import '../../language/screens/language_screen.dart';
import '../../widget_gallery/screens/widget_gallery_screen.dart';
import '../controller/splash_controller.dart';
import '../widgets/splash_logo.dart';

/// Splash loading. Figma "Loading · Animation" → 6 · Splash loading
/// (frames 86:209 → 86:219 → 86:229, 700 ms each, ease out).
///
/// `brand/primary` screen, logo tile + "MediBela" + tagline centred with
/// 16 gaps, and a thin white bar with "Getting things ready…" below.
/// Reduce motion: no pill rotation, no fades, still bar.
///
/// State: [splashProvider] (autoDispose). Animations watch `stage` /
/// `progress` with `.select`; navigation is a one-off side effect, so it
/// uses `ref.listen` on `next`.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  static const _pillStartTurns = -35 / 360;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(splashProvider.select((s) => s.next), (_, next) {
      if (next != null) _goTo(next);
    });

    final stage = ref.watch(splashProvider.select((s) => s.stage));
    final progress = ref.watch(splashProvider.select((s) => s.progress));

    final c = context.colors;
    final reduceMotion = context.reduceMotion;
    final anim = reduceMotion ? Duration.zero : SplashTiming.stage;
    final showBrand = stage != SplashStage.hidden;
    final showTagline = stage == SplashStage.ready;
    final onBrand = c.onPrimary;

    Widget fade(bool visible, Widget child) => AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: anim,
      curve: Curves.easeOut,
      child: child,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Figma shows the dark status bar on the teal splash.
      value: SystemUiOverlayStyle.dark,
      // The splash is always English (brand screen), whatever the app
      // language: fixed strings, the Figma Latin styles (AppTextStyles, not
      // context.text) and left-to-right, so the bar fills from the left.
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Scaffold(
          backgroundColor: c.primary,
          body: CustomMultiChildLayout(
            delegate: _SplashLayout(safe: MediaQuery.paddingOf(context)),
            children: [
              LayoutId(
                id: _SplashSlot.brand,
                child: Padding(
                  padding: AppSpacing.screenPadding,
                  child: Column(
                    mainAxisSize: .min,
                    children: [
                      fade(
                        showBrand,
                        SplashLogo(
                          pillTurns: showBrand || reduceMotion
                              ? 0
                              : _pillStartTurns,
                          duration: anim,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      fade(
                        showBrand,
                        Text(
                          'MediBela',
                          textAlign: .center,
                          style: AppTextStyles.headline.copyWith(
                            color: onBrand,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      fade(
                        showTagline,
                        SizedBox(
                          width: AppSizes.splashTaglineWidth,
                          child: Text(
                            'Your medicines, on time. Your health, in one place.',
                            textAlign: .center,
                            style: AppTextStyles.body.copyWith(color: onBrand),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              LayoutId(
                id: _SplashSlot.bar,
                child: fade(
                  showBrand,
                  Column(
                    mainAxisSize: .min,
                    children: [
                      SizedBox(
                        width: AppSizes.splashBarWidth,
                        child: AppProgressBar(
                          value: progress,
                          height: AppSizes.splashBarHeight,
                          color: onBrand,
                          trackColor: onBrand.withValues(alpha: 0.25),
                          duration: SplashTiming.stage,
                        ),
                      ),
                      const SizedBox(height: AppSizes.splashBarLabelGap),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          'Getting things ready…',
                          textAlign: .center,
                          style: AppTextStyles.caption.copyWith(color: onBrand),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------

  /// Replaces the splash (nothing to go back to). AppNav handles Reduce
  /// motion.
  void _goTo(SplashNext next) {
    // TODO(routes): Home doesn't exist yet; it opens the widget gallery.
    final Widget page = switch (next) {
      SplashNext.language => const LanguageScreen(),
      SplashNext.intro => const IntroScreen(mode: IntroMode.update),
      SplashNext.home => const WidgetGalleryScreen(),
    };
    AppNav.off<void>(page, transition: .fade, duration: SplashTiming.exitFade);
  }
}

enum _SplashSlot { brand, bar }

/// Figma positions on any screen size:
/// - brand block (logo, name, tagline) centred on the screen;
/// - bar at y 640 / 874 of the screen, but at least
///   [AppSizes.splashBarMinGap] below the brand block (large text);
/// - if that pushes the bar under the home indicator, both move up, never
///   above the status bar.
class _SplashLayout extends MultiChildLayoutDelegate {
  _SplashLayout({required this.safe});

  final EdgeInsets safe;

  @override
  void performLayout(Size size) {
    final loose = BoxConstraints.loose(size);
    final brand = layoutChild(_SplashSlot.brand, loose);
    final bar = layoutChild(_SplashSlot.bar, loose);

    var brandTop = (size.height - brand.height) / 2;
    var barTop = math.max(
      size.height * AppSizes.splashBarTopFraction,
      brandTop + brand.height + AppSizes.splashBarMinGap,
    );

    final overflow = barTop + bar.height - (size.height - safe.bottom);
    if (overflow > 0) {
      final shift = math.min(overflow, math.max(0.0, brandTop - safe.top));
      brandTop -= shift;
      barTop -= shift;
    }

    positionChild(
      _SplashSlot.brand,
      Offset((size.width - brand.width) / 2, brandTop),
    );
    positionChild(
      _SplashSlot.bar,
      Offset((size.width - bar.width) / 2, barTop),
    );
  }

  @override
  bool shouldRelayout(_SplashLayout oldDelegate) => oldDelegate.safe != safe;
}
