import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/common/widgets/widgets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/l10n.dart';
import '../../../core/utils/navigation.dart';
import '../../widget_gallery/screens/widget_gallery_screen.dart';
import '../controller/intro_controller.dart';
import '../models/intro_page.dart';
import '../widgets/intro_art.dart';
import '../widgets/intro_hero.dart';

/// Onboarding step 3: the intro carousel. Figma "3.1 / 3.2 / 3.3 Intro"
/// (29:211, 29:246, 29:281).
///
/// "Skip" top end → picture card (430, scales down on small phones) →
/// title + body → page dots → fixed bottom bar with Next / Get started.
/// Swipe or tap Next to move; RTL swipes and dots mirror on their own.
///
/// State: [introProvider] (autoDispose) holds the settled page; only the
/// bottom bar watches it (label Next → Get started). Each page draws its
/// own dots, as in Figma, so the pages themselves never rebuild.
///
/// Picture animations (Figma 112:168): one repeating [AnimationController]
/// per page, one loop = [IntroPage.artLoop]. `IntroArt` turns the loop into
/// smooth per-element motion that ends on frame 1, so repeating is
/// seamless. Only the page on screen loops: `ref.listen(introProvider)`
/// (a side effect, so listen, not watch) stops the other pages and
/// restarts the new one from the start, so swiping back replays it. The
/// loop never changes the page; only Next or a swipe does. With Reduce
/// motion the pages show the settled last frame and nothing runs.
/// The next page is built ahead (`allowImplicitScrolling`) so its icons
/// are loaded before it slides in.
/// `ConsumerStatefulWidget` only to own the [PageController] and the
/// animation controllers (no setState).
class IntroScreen extends ConsumerStatefulWidget {
  const IntroScreen({super.key});

  @override
  ConsumerState<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends ConsumerState<IntroScreen>
    with TickerProviderStateMixin {
  final _pages = PageController();

  late final Map<IntroPage, AnimationController> _art = {
    for (final p in IntroPage.values)
      p: AnimationController(vsync: this, duration: p.artLoop),
  };

  static const _slide = Duration(milliseconds: 300);

  @override
  void initState() {
    super.initState();
    // Page 1 plays as the screen opens (after the first frame, once the
    // MediaQuery for Reduce motion can be read).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _playArt(ref.read(introProvider));
    });
  }

  @override
  void dispose() {
    for (final c in _art.values) {
      c.dispose();
    }
    _pages.dispose();
    super.dispose();
  }

  /// Loops [page]'s picture animation from frame 1 and stops the others
  /// (off-screen pages don't use battery).
  void _playArt(IntroPage page) {
    if (context.reduceMotion) return; // pages already show the last frame
    for (final MapEntry(key: p, value: c) in _art.entries) {
      if (p != page) c.stop();
    }
    _art[page]!
      ..value = 0
      ..repeat();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reduceMotion = context.reduceMotion;
    ref.listen(introProvider, (_, page) => _playArt(page));

    return AppScaffold(
      // Pages run edge to edge so a swipe isn't clipped at the margins;
      // each page adds the 20 pt side margins itself.
      padding: EdgeInsets.zero,
      // Skip: the link has 4 pt inner padding, so the text still ends at
      // the 20 pt margin; its row is 44 tall for the tap target.
      headerPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screen - AppSpacing.xxs,
      ),
      header: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: AppLinkButton(
          label: l10n.introSkip,
          color: context.colors.textSecondary,
          onPressed: _finish,
        ),
      ),
      bottomBar: Consumer(
        builder: (context, ref, _) {
          final page = ref.watch(introProvider);
          return BottomActionBar(
            label: page.isLast ? l10n.introGetStarted : l10n.introNext,
            onSimplePressed: () => _next(page),
          );
        },
      ),
      body: PageView(
        controller: _pages,
        allowImplicitScrolling: true,
        onPageChanged: (i) => ref.read(introProvider.notifier).setPage(i),
        children: [
          for (final p in IntroPage.values)
            _IntroPageView(page: p, art: _art[p]!, still: reduceMotion),
        ],
      ),
    );
  }

  void _next(IntroPage current) {
    if (current.isLast) return _finish();
    final target = current.index + 1;
    if (context.reduceMotion) {
      _pages.jumpToPage(target);
    } else {
      _pages.animateToPage(target, duration: _slide, curve: Curves.easeOut);
    }
  }

  /// Skip and Get started both end the intro (nothing to go back to).
  ///
  /// TODO(routes): open "4 Who is it for" (29:318) when it's built; the
  /// widget gallery stands in until then.
  /// Not the end of onboarding: `OnboardingRepo.markDone` is called on the
  /// last step ("8 Account"), so a restart before that reopens the Language screen.
  void _finish() => AppNav.off<void>(const WidgetGalleryScreen());
}

/// One page: animated picture card, title, body, dots. Scrolls when the text is
/// large (Elder, big text scale, Bangla / Hindi).
class _IntroPageView extends StatelessWidget {
  const _IntroPageView({
    required this.page,
    required this.art,
    required this.still,
  });

  final IntroPage page;

  /// The page's looping picture animation (0 → 1 = one loop).
  final Animation<double> art;

  /// Reduce motion: the picture shows its settled last frame.
  final bool still;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final elder = context.isElderMode;
    final heroHeight =
        (MediaQuery.sizeOf(context).height * AppSizes.introHeroHeightFraction)
            .clamp(AppSizes.introHeroMinHeight, AppSizes.introHeroHeight);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        0,
        AppSpacing.screen,
        AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          IntroHero(
            height: heroHeight,
            child: IntroArt(page: page, animation: art, still: still),
          ),
          const SizedBox(height: AppSizes.introTextTop),
          Semantics(
            header: true,
            child: Text(
              page.title(l10n),
              style: elder ? context.text.elderTitle : context.text.title,
            ),
          ),
          const SizedBox(height: AppSizes.introTitleGap),
          Text(
            page.body(l10n),
            style: (elder ? context.text.elderBody : context.text.body)
                .copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: AppSpacing.screen),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppPageDots(
              count: IntroPage.values.length,
              index: page.index,
              semanticsLabel: l10n.introPageLabel(
                page.index + 1,
                IntroPage.values.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
