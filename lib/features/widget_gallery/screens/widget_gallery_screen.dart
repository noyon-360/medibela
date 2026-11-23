import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medibela/features/onboarding/repo/onboarding_repo.dart';

import '../../../core/common/widgets/widgets.dart';
import '../../../core/constants/assets_const.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../controller/widget_gallery_controller.dart';
import '../widgets/gallery_widgets.dart';

void _toast(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(text), duration: const Duration(seconds: 1)),
    );
}

Future<void> _fakeApi([int ms = 1500]) =>
    Future.delayed(Duration(milliseconds: ms));

/// DEMO ONLY — shows every widget in `core/common/widgets`, labelled with
/// the Figma screens that use it. Switch the colour mode at the top to see
/// Standard / Elder / High contrast.
///
/// Riverpod pattern used here (same as every feature screen):
/// - `ref.watch(provider.select((s) => s.field))` in build → rebuilds only
///   when that field changes.
/// - `ref.read(provider.notifier).action()` in callbacks → never in build.
/// - `ref.listen` for one-off side effects (snackbars, navigation).
/// - Small `Consumer`s around the parts that change, so the long list
///   itself is never rebuilt.
class WidgetGalleryScreen extends ConsumerWidget {
  const WidgetGalleryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Side effect, not UI: show a snackbar once when the upload finishes.
    ref.listen(widgetGalleryProvider.select((s) => s.upload), (prev, next) {
      if (next >= 1 && (prev ?? 0) < 1) {
        _toast(context, 'Prescription uploaded');
      }
    });

    // The scaffold only cares about `pageLoading`.
    final loading = ref.watch(
      widgetGalleryProvider.select((s) => s.pageLoading),
    );

    return AppScaffold(
      isLoading: loading,
      // ── AppHeader.large ─────────────────────────────────────────────────
      header: AppHeader.large(
        title: 'Widget gallery',
        trailing: AppIconButton.filled(
          icon: AppAssets.icons.plus,
          onSimplePressed: () {
            _toast(context, 'AppIconButton.filled tapped');
            ref.read(onboardingRepoProvider).clear();
          },
        ),
      ),
      // ── AppBottomNavBar ─────────────────────────────────────────────────
      bottomBar: Consumer(
        builder: (context, ref, _) {
          final index = ref.watch(
            widgetGalleryProvider.select((s) => s.navIndex),
          );
          return AppBottomNavBar(
            currentIndex: index,
            onTap: (i) =>
                ref.read(widgetGalleryProvider.notifier).setNavIndex(i),
          );
        },
      ),
      // const → never rebuilt when the loader or nav index changes.
      body: const _GalleryBody(),
    );
  }
}

/// The long demo list. Watches nothing itself; each changing part is
/// wrapped in its own [Consumer].
class _GalleryBody extends ConsumerWidget {
  const _GalleryBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      children: [
        // ─────────────────────────────────────────────────────────────
        GalleryDemo(
          name: 'Colour mode (AppTheme)',
          usedOn: 'Settings → Accessibility (Elder mode, High contrast)',
          child: Consumer(
            builder: (context, ref, _) {
              final mode = ref.watch(themeModeProvider);
              return AppChipRow(
                options: const ['Standard', 'Elder', 'High contrast'],
                selectedIndex: mode.index,
                onSelected: (i) => ref
                    .read(themeModeProvider.notifier)
                    .set(AppThemeMode.values[i]),
              );
            },
          ),
        ),

        // ───────────────────────── SCAFFOLD / HEADER ─────────────────
        const GallerySection('Layout & header'),
        const GalleryDemo(
          name: 'AppScaffold',
          usedOn: 'Every mobile screen (this whole page is one)',
          child: GalleryNote(
            'Wraps the page: header slot, 20 px side padding, bottom bar, '
            'loading overlay. See "AppLoadingIndicator" below to try '
            'isLoading.',
          ),
        ),
        GalleryDemo(
          name: 'AppHeader (back + title)',
          usedOn:
              'Medicine detail, Add medicine, Add · Scan result / Schedule / '
              'Review, Language, Reminders, Voice assistant, Privacy and '
              'backup, Accessibility, Cart, Checkout',
          child: AppHeader(
            title: 'Set schedule',
            showBack: true,
            onBack: () => _toast(context, 'Back tapped'),
          ),
        ),
        GalleryDemo(
          name: 'AppHeader (back + title + trailing)',
          usedOn: 'Medicine detail ("…" more button)',
          child: AppHeader(
            title: 'Medicine',
            showBack: true,
            onBack: () => _toast(context, 'Back tapped'),
            trailing: AppIconButton(
              icon: AppAssets.icons.more,
              onSimplePressed: () => _toast(context, 'More tapped'),
            ),
          ),
        ),
        GalleryDemo(
          name: 'AppHeader.large',
          usedOn: 'Today, My medicines, Account, Records, Orders, Store home',
          child: AppHeader.large(
            title: 'Today',
            trailing: AppIconButton(
              icon: AppAssets.icons.calendar,
              onSimplePressed: () => _toast(context, 'Calendar tapped'),
            ),
          ),
        ),
        GalleryDemo(
          name: 'AppHeader.custom + AppAvatar',
          usedOn: 'Home (avatar + "Good morning" + bell)',
          child: AppHeader.custom(
            leading: const AppAvatar(name: 'Noyon'),
            middle: Column(
              crossAxisAlignment: .start,
              mainAxisSize: .min,
              children: [
                Text(
                  'Good morning',
                  style: context.text.caption.copyWith(color: c.textSecondary),
                ),
                Text(
                  'Noyon',
                  style: context.text.heading.copyWith(color: c.textPrimary),
                ),
              ],
            ),
            trailing: AppIconButton(
              icon: AppAssets.icons.bell,
              onSimplePressed: () => _toast(context, 'Bell tapped'),
            ),
          ),
        ),
        GalleryDemo(
          name: 'StepProgressBar',
          usedOn:
              'Add · Scan result (1/3), Add · Schedule (2/3), '
              'Add · Review (3/3)',
          child: Consumer(
            builder: (context, ref, _) {
              final step = ref.watch(
                widgetGalleryProvider.select((s) => s.step),
              );
              return Column(
                crossAxisAlignment: .stretch,
                children: [
                  StepProgressBar(totalSteps: 3, currentStep: step),
                  const SizedBox(height: AppSpacing.sm),
                  AppChipRow(
                    options: const ['Step 1', 'Step 2', 'Step 3'],
                    selectedIndex: step - 1,
                    onSelected: (i) =>
                        ref.read(widgetGalleryProvider.notifier).setStep(i + 1),
                  ),
                ],
              );
            },
          ),
        ),
        GalleryDemo(
          name: 'AppPageDots',
          usedOn: 'Intro 1–3 (onboarding carousel): active 24×8, dots 8×8',
          child: Row(
            children: [
              Consumer(
                builder: (context, ref, _) {
                  final page = ref.watch(
                    widgetGalleryProvider.select((s) => s.introPage),
                  );
                  return AppPageDots(count: 3, index: page);
                },
              ),
              const Spacer(),
              AppLinkButton(
                label: 'Next dot',
                onPressed: () =>
                    ref.read(widgetGalleryProvider.notifier).nextIntroPage(),
              ),
            ],
          ),
        ),

        // ───────────────────────── BUTTONS ───────────────────────────
        const GallerySection('Buttons (tap = sync, async ones animate)'),
        GalleryDemo(
          name: 'AppPrimaryButton',
          usedOn:
              'Continue / Next / Get started (Onboarding), Create account, '
              'Save medicine, Looks right, Reorder, I took it now, Done',
          child: Column(
            children: [
              AppPrimaryButton(
                label: 'Continue (sync)',
                onSimplePressed: () => _toast(context, 'onSimplePressed'),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppPrimaryButton(
                label: 'Save medicine (async)',
                loadingLabel: 'Saving…',
                onAsyncPressed: () async {
                  await _fakeApi();
                  if (!context.mounted) return;
                  _toast(context, 'Saved!');
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              AppPrimaryButton(
                label: 'With icon',
                icon: AppAssets.icons.check,
                onSimplePressed: () => _toast(context, 'Icon button'),
              ),
              const SizedBox(height: AppSpacing.sm),
              const AppPrimaryButton(label: 'Disabled (no callback)'),
            ],
          ),
        ),
        GalleryDemo(
          name: 'AppSecondaryButton',
          usedOn:
              'Not now (Permissions), Retake photo (Scan result), '
              'Edit (Medicine detail), Call my pharmacist (Missed dose sheet)',
          child: AppSecondaryButton(
            label: 'Not now',
            onSimplePressed: () => _toast(context, 'Secondary tapped'),
          ),
        ),
        GalleryDemo(
          name: 'AppOutlineButton',
          usedOn:
              'Skip, use offline / Google / Apple (Account), '
              'Skip this dose (Missed dose sheet)',
          child: Column(
            children: [
              AppOutlineButton(
                label: 'Skip, use offline',
                onSimplePressed: () => _toast(context, 'Outline tapped'),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: AppOutlineButton(
                      label: 'Google',
                      onAsyncPressed: _fakeApi,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppOutlineButton(
                      label: 'Apple',
                      onAsyncPressed: _fakeApi,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        GalleryDemo(
          name: 'AppOutlineButton(color: onPrimary) on teal',
          usedOn: 'Home "Next dose" card (Snooze), Alarm (Snooze 10 min, Skip)',
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: c.primary,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Row(
              children: [
                Expanded(
                  child: AppOutlineButton(
                    label: 'Snooze 10 min',
                    color: c.onPrimary,
                    onSimplePressed: () => _toast(context, 'Snoozed'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppOutlineButton(
                    label: 'Skip',
                    color: c.onPrimary,
                    onSimplePressed: () => _toast(context, 'Skipped'),
                  ),
                ),
              ],
            ),
          ),
        ),
        GalleryDemo(
          name: 'AppDangerButton',
          usedOn: 'Delete all my data (Privacy and backup), Elder · Emergency',
          child: AppDangerButton(
            label: 'Delete all my data',
            icon: AppAssets.icons.trash,
            onSimplePressed: () async {
              final ok = await AppDialogs.confirm(
                context,
                title: 'Delete all data?',
                message:
                    'This removes every medicine and record from this '
                    'phone.',
                confirmLabel: 'Delete',
                isDestructive: true,
              );
              if (!context.mounted) return;
              _toast(context, ok ? 'Confirmed' : 'Cancelled');
            },
          ),
        ),
        GalleryDemo(
          name: 'AppIconButton / .filled / .soft',
          usedOn:
              'Header back & "…" (default), My medicines "+" (filled), '
              'Home quick actions Add / Scan / Records / Emergency (soft)',
          child: Row(
            children: [
              AppIconButton(
                icon: AppAssets.icons.back,
                onSimplePressed: () => _toast(context, 'Back'),
              ),
              const SizedBox(width: AppSpacing.sm),
              AppIconButton.filled(
                icon: AppAssets.icons.plus,
                onAsyncPressed: _fakeApi,
              ),
              const SizedBox(width: AppSpacing.sm),
              AppIconButton.soft(
                icon: AppAssets.icons.pill,
                onSimplePressed: () => _toast(context, 'Add'),
              ),
              const SizedBox(width: AppSpacing.sm),
              AppIconButton.soft(
                icon: AppAssets.icons.scan,
                onSimplePressed: () => _toast(context, 'Scan'),
              ),
              const SizedBox(width: AppSpacing.sm),
              AppIconButton.soft(
                icon: AppAssets.icons.shield,
                onSimplePressed: () => _toast(context, 'Emergency'),
              ),
            ],
          ),
        ),
        GalleryDemo(
          name: 'AppDashedButton',
          usedOn: 'Add · Schedule ("Add another time")',
          child: AppDashedButton(
            label: 'Add another time',
            onPressed: () => _toast(context, 'Add time'),
          ),
        ),
        GalleryDemo(
          name: 'AppLinkButton',
          usedOn: 'Home ("See all"), Intro 1–3 ("Skip")',
          child: Row(
            children: [
              AppLinkButton(
                label: 'See all',
                onPressed: () => _toast(context, 'See all'),
              ),
              const SizedBox(width: AppSpacing.lg),
              AppLinkButton(
                label: 'Skip',
                color: c.textSecondary,
                onPressed: () => _toast(context, 'Skip'),
              ),
            ],
          ),
        ),

        // ───────────────────────── INPUTS ────────────────────────────
        const GallerySection('Inputs'),
        GalleryDemo(
          name: 'AppTextField',
          usedOn:
              'Account (onboarding), Add · Scan result, Add record, '
              'Edit emergency card, Caregiver · Invite, Checkout',
          child: Column(
            children: [
              AppTextField(
                hint: 'Email or phone number',
                prefixIcon: AppAssets.icons.mail,
                keyboardType: .emailAddress,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                hint: 'Password',
                prefixIcon: AppAssets.icons.lock,
                isPassword: true,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                label: 'Medicine name (with validator)',
                hint: 'Type and clear to see the error',
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Please enter a name' : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              const AppTextField(
                label: 'Notes',
                hint: 'Multiline',
                maxLines: 3,
              ),
            ],
          ),
        ),
        GalleryDemo(
          name: 'AppSearchField',
          usedOn: 'Store home, My medicines, Language, Search results',
          child: AppSearchField(
            hint: 'Search medicines, brands, health products',
            onMicTap: () => _toast(context, 'Mic tapped'),
          ),
        ),

        // ───────────────────────── CHIPS / TOGGLES ───────────────────
        const GallerySection('Chips & toggles'),
        GalleryDemo(
          name: 'AppChipRow + AppChoiceChip',
          usedOn:
              'Add · Schedule (Daily / Weekly / As needed), '
              'My medicines (Active / As needed / Finished), Store home',
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Consumer(
                builder: (context, ref, _) {
                  final selected = ref.watch(
                    widgetGalleryProvider.select((s) => s.frequency),
                  );
                  return AppChipRow(
                    options: const ['Daily', 'Weekly', 'As needed'],
                    selectedIndex: selected,
                    onSelected: (i) => ref
                        .read(widgetGalleryProvider.notifier)
                        .setFrequency(i),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              Consumer(
                builder: (context, ref, _) {
                  final selected = ref.watch(
                    widgetGalleryProvider.select((s) => s.category),
                  );
                  return AppChipRow(
                    options: const [
                      'All',
                      'Pain relief',
                      'Vitamins',
                      'Diabetes',
                      'Heart',
                      'Baby care',
                    ],
                    selectedIndex: selected,
                    onSelected: (i) =>
                        ref.read(widgetGalleryProvider.notifier).setCategory(i),
                  );
                },
              ),
            ],
          ),
        ),
        const GalleryDemo(
          name: 'StatusChip',
          usedOn: 'Dose card (Home, Today), Medicine detail, Caregiver · Amma',
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  StatusChip(status: DoseStatus.taken),
                  StatusChip(status: DoseStatus.missed),
                  StatusChip(status: DoseStatus.upcoming),
                ],
              ),
              SizedBox(height: AppSpacing.sm),
              Text('compact: true (inside dose rows on Today):'),
              SizedBox(height: AppSpacing.xxs),
              Wrap(
                spacing: AppSpacing.md,
                children: [
                  StatusChip(status: DoseStatus.taken, compact: true),
                  StatusChip(status: DoseStatus.missed, compact: true),
                  StatusChip(status: DoseStatus.upcoming, compact: true),
                ],
              ),
            ],
          ),
        ),
        GalleryDemo(
          name: 'AppSwitch',
          usedOn:
              'Permissions, Add · Schedule ("Remind me to refill"), '
              'Reminders, Voice assistant, Privacy and backup, Accessibility',
          child: Consumer(
            builder: (context, ref, _) {
              final refill = ref.watch(
                widgetGalleryProvider.select((s) => s.refill),
              );
              return Row(
                children: [
                  AppSwitch(
                    value: refill,
                    onChanged: (v) =>
                        ref.read(widgetGalleryProvider.notifier).setRefill(v),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  AppSwitch(
                    value: !refill,
                    onChanged: (v) =>
                        ref.read(widgetGalleryProvider.notifier).setRefill(!v),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  AppSwitch(value: true, enabled: false, onChanged: (_) {}),
                ],
              );
            },
          ),
        ),

        // ───────────────────────── LISTS / CARDS ─────────────────────
        const GallerySection('Cards & lists'),
        const GalleryDemo(
          name: 'SectionHeader',
          usedOn:
              'Home ("Today · 1 of 4 taken" + See all), Add · Schedule '
              '("How often?", "Times"), Store home',
          child: SectionHeader(title: 'Today · 1 of 4 taken', onAction: _noop),
        ),
        const GalleryDemo(
          name: 'SectionLabel',
          usedOn:
              'Today (MORNING / AFTERNOON / NIGHT), Account '
              '(PREFERENCES / DATA / SUPPORT), Reminders, Privacy and backup',
          child: SectionLabel('Preferences'),
        ),
        GalleryDemo(
          name: 'AppCardGroup + AppListTile + AppIconTile',
          usedOn:
              'Account, Language, Reminders, Privacy and backup, Accessibility, '
              'Add · Schedule, Review, Medicine detail, Add medicine',
          child: AppCardGroup(
            children: [
              Consumer(
                builder: (context, ref, _) {
                  final language = ref.watch(
                    widgetGalleryProvider.select((s) => s.language),
                  );
                  return AppListTile(
                    title: 'Language',
                    icon: AppAssets.icons.globe,
                    value: language,
                    onTap: () => ref
                        .read(widgetGalleryProvider.notifier)
                        .toggleLanguage(),
                  );
                },
              ),
              AppListTile(
                title: 'Reminders',
                subtitle: 'Alarm, snooze, quiet hours',
                icon: AppAssets.icons.bell,
                onTap: () => _toast(context, 'Reminders'),
              ),
              AppListTile(
                title: 'Remind me to refill',
                subtitle: 'At 5 left',
                icon: AppAssets.icons.package,
                trailing: Consumer(
                  builder: (context, ref, _) {
                    final refill = ref.watch(
                      widgetGalleryProvider.select((s) => s.refill),
                    );
                    return AppSwitch(
                      value: refill,
                      onChanged: (v) =>
                          ref.read(widgetGalleryProvider.notifier).setRefill(v),
                    );
                  },
                ),
              ),
              AppListTile(
                title: 'Quiet hours',
                subtitle: '10:00 PM – 6:00 AM',
                icon: AppAssets.icons.moon,
                trailing: Consumer(
                  builder: (context, ref, _) {
                    final on = ref.watch(
                      widgetGalleryProvider.select((s) => s.quietHours),
                    );
                    return AppSwitch(
                      value: on,
                      onChanged: (v) => ref
                          .read(widgetGalleryProvider.notifier)
                          .setQuietHours(v),
                    );
                  },
                ),
              ),
              AppListTile(
                title: 'Delete all my data',
                icon: AppAssets.icons.trash,
                color: c.statusMissed,
                onTap: () => _toast(context, 'Danger row'),
              ),
            ],
          ),
        ),
        GalleryDemo(
          name: 'AppListTile · selectable (showChevron: false, padding)',
          usedOn: 'Language (onboarding), via LanguageTile',
          child: AppCardGroup(
            children: [
              AppListTile(
                title: 'English',
                subtitle: 'English',
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 14,
                ),
                showChevron: false,
                trailing: AppSvg.icon(
                  AppAssets.icons.check,
                  size: 22,
                  color: c.primary,
                ),
                onTap: () => _toast(context, 'English'),
              ),
              AppListTile(
                title: 'বাংলা',
                subtitle: 'Bangla',
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 14,
                ),
                showChevron: false,
                onTap: () => _toast(context, 'বাংলা'),
              ),
            ],
          ),
        ),
        GalleryDemo(
          name: 'AppListTile with leading AppAvatar',
          usedOn: 'Account (profile row), Caregiver · People',
          child: AppCardGroup(
            children: [
              AppListTile(
                title: 'Noyon',
                subtitle: 'Offline mode · Not backed up',
                leading: const AppAvatar(name: 'Noyon', size: 48),
                onTap: () => _toast(context, 'Profile'),
              ),
            ],
          ),
        ),
        GalleryDemo(
          name: 'AppCard (plain / selected) + AppAssistantOrb',
          usedOn:
              'Choose assistant & Voice assistant (selected = teal border), '
              'Who is it for, Doing well today card (Today)',
          child: Consumer(
            builder: (context, ref, _) {
              final voice = ref.watch(
                widgetGalleryProvider.select((s) => s.voice),
              );
              return Row(
                children: [
                  Expanded(
                    child: AppCard(
                      selected: voice == AssistantVoice.female,
                      onTap: () => ref
                          .read(widgetGalleryProvider.notifier)
                          .setVoice(AssistantVoice.female),
                      child: VoiceChoiceCard(
                        voice: AssistantVoice.female,
                        selected: voice == AssistantVoice.female,
                        title: 'Aria',
                        subtitle: 'Female voice',
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppCard(
                      selected: voice == AssistantVoice.male,
                      onTap: () => ref
                          .read(widgetGalleryProvider.notifier)
                          .setVoice(AssistantVoice.male),
                      child: VoiceChoiceCard(
                        voice: AssistantVoice.male,
                        selected: voice == AssistantVoice.male,
                        title: 'Rohan',
                        subtitle: 'Male voice',
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        GalleryDemo(
          name: 'AppAssistantOrb (sizes)',
          usedOn:
              'Home / Today floating voice button (40), Alarm "Read this '
              'aloud" (24), Assistant sheet',
          child: Row(
            children: [
              Consumer(
                builder: (context, ref, _) {
                  final voice = ref.watch(
                    widgetGalleryProvider.select((s) => s.voice),
                  );
                  return Row(
                    children: [
                      AppAssistantOrb(
                        voice: voice,
                        size: 40,
                        onTap: () => _toast(context, 'Open Assistant sheet'),
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      AppAssistantOrb(voice: voice, size: 24),
                    ],
                  );
                },
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'Read this aloud',
                style: context.text.label.copyWith(color: c.textPrimary),
              ),
            ],
          ),
        ),
        GalleryDemo(
          name: 'AppAssistantOrb · animation (state:)',
          usedOn:
              'Assistant sheet & Voice assistant: idle = waiting (breathing), '
              'listening = mic open (wave + ring). Tap a chip to switch.',
          child: Consumer(
            builder: (context, ref, _) {
              final orbState = ref.watch(
                widgetGalleryProvider.select((s) => s.orbState),
              );
              return Column(
                crossAxisAlignment: .start,
                children: [
                  AppChipRow(
                    options: const ['Still', 'Idle', 'Listening'],
                    selectedIndex: orbState.index,
                    onSelected: (i) => ref
                        .read(widgetGalleryProvider.notifier)
                        .setOrbState(AssistantOrbState.values[i]),
                  ),
                  // Room for the listening ring (134 px around a 96 px orb).
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    mainAxisAlignment: .spaceEvenly,
                    children: [
                      for (final v in AssistantVoice.values)
                        AppAssistantOrb(voice: v, state: orbState, size: 96),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              );
            },
          ),
        ),

        // ───────────────────────── BANNERS ───────────────────────────
        const GallerySection('Banners'),
        const GalleryDemo(
          name: 'AppBanner.offline',
          usedOn: 'State · Offline (Figma "Banner/Offline")',
          child: AppBanner.offline(),
        ),
        const GalleryDemo(
          name: 'AppBanner.note',
          usedOn:
              'Medicine detail, Add · Review, Voice assistant, '
              'Missed dose sheet, Choose assistant (safety footnotes)',
          child: AppBanner.note(
            message:
                'Follow your doctor or pharmacist. This app does not '
                'give medical advice.',
          ),
        ),
        GalleryDemo(
          name: 'AppBanner (offer)',
          usedOn: 'Home ("Metformin running low")',
          child: AppBanner(
            message: 'Metformin running low',
            type: AppBannerType.offer,
            trailing: AppLinkButton(
              label: 'Reorder',
              onPressed: () => _toast(context, 'Reorder'),
            ),
          ),
        ),
        GalleryDemo(
          name: 'AppBanner (danger)',
          usedOn: 'State · Error, Emergency card',
          child: AppBanner(
            message: 'Something went wrong. Your data is safe.',
            type: AppBannerType.danger,
            trailing: AppLinkButton(
              label: 'Retry',
              color: c.emergencyText,
              onPressed: () => _toast(context, 'Retry'),
            ),
          ),
        ),

        // ───────────────────────── OVERLAYS ──────────────────────────
        const GallerySection('Dialogs, sheets & loading'),
        GalleryDemo(
          name: 'AppDialogs.confirm',
          usedOn: 'Delete all my data, Log out, Remove medicine',
          child: AppOutlineButton(
            label: 'Open confirm dialog',
            onSimplePressed: () async {
              final ok = await AppDialogs.confirm(
                context,
                title: 'Log out?',
                message: 'Your medicines stay on this phone.',
                confirmLabel: 'Log out',
              );
              if (!context.mounted) return;
              _toast(context, ok ? 'Confirmed' : 'Cancelled');
            },
          ),
        ),
        GalleryDemo(
          name: 'AppDialogs.sheet + BottomActionBar-style content',
          usedOn: 'Missed dose sheet, Assistant sheet',
          child: AppOutlineButton(
            label: 'Open "Missed dose" sheet',
            onSimplePressed: () => AppDialogs.sheet<void>(
              context,
              builder: (ctx) =>
                  MissedDoseSheet(onDone: (m) => _toast(context, m)),
            ),
          ),
        ),

        // ───────────────────────── LOADING ───────────────────────────
        const GallerySection('Loading (Figma "Loading · Animation")'),
        const GalleryDemo(
          name: 'Timing rules (AppLoadingTiming)',
          usedOn: 'All loaders below',
          child: GalleryNote(
            'Spinner 1 turn/s, stops on a whole turn · Skeleton 1.2 s pulse '
            '· Dots 0.9 s · Loader waits 300 ms, stays ≥ 500 ms · Reduce '
            'motion: no rotation / pulse · Elder: bigger spinner + label.',
          ),
        ),
        const GalleryDemo(
          name: '1 · AppSpinner / AppLoadingIndicator',
          usedOn:
              'State · Loading, AppScaffold(isLoading: true) '
              '(28 px, Elder 44 px + "Loading…")',
          child: Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.md,
            crossAxisAlignment: .center,
            children: [
              AppSpinner(size: 56),
              AppLoadingIndicator(),
              AppLoadingIndicator(label: 'Loading your medicines…'),
            ],
          ),
        ),
        GalleryDemo(
          name: '2 · Button loading (loadingLabel)',
          usedOn:
              'Save medicine, Create account, Checkout "Place order", '
              'Reorder · size never changes, only the spinner turns',
          child: Column(
            children: [
              AppPrimaryButton(
                label: 'Save medicine',
                loadingLabel: 'Saving…',
                onAsyncPressed: () => _fakeApi(2000),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: AppSecondaryButton(
                      label: 'No label',
                      onAsyncPressed: () => _fakeApi(2000),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppOutlineButton(
                      label: 'Fast (150 ms)',
                      loadingLabel: 'Never shown',
                      onAsyncPressed: () async {
                        await _fakeApi(150);
                        if (!context.mounted) return;
                        _toast(
                          context,
                          'Done before 300 ms → no spinner shown',
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              AppDangerButton(
                label: 'Fails after 1 s',
                loadingLabel: 'Deleting…',
                onAsyncPressed: () async {
                  try {
                    await _fakeApi(1000);
                    throw Exception('Network error');
                  } catch (e) {
                    if (!context.mounted) return;
                    _toast(context, 'Error reached the screen: $e');
                  }
                },
              ),
            ],
          ),
        ),
        GalleryDemo(
          name: '3 · AppSkeleton + AppSkeletonTile / AppSkeletonBox',
          usedOn:
              'State · Loading, first load of Today, Medicines, Records, '
              'Orders, Store home',
          child: AppSkeleton(
            child: Column(
              crossAxisAlignment: .start,
              children: const [
                AppSkeletonTile.text(),
                SizedBox(height: AppSpacing.xs),
                AppSkeletonTile(),
                SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    AppSkeletonBox(width: 96, height: 96, radius: 16),
                    SizedBox(width: AppSpacing.sm),
                    Expanded(child: AppSkeletonBox(height: 96, radius: 16)),
                  ],
                ),
              ],
            ),
          ),
        ),
        GalleryDemo(
          name: '4 · AppUploadProgress / AppProgressBar',
          usedOn:
              'Prescription upload, Add record (photo), Back up to my '
              'account, Splash (bar only) · follows REAL progress, never a '
              'fake loop',
          child: Column(
            crossAxisAlignment: .stretch,
            children: [
              // Watches two fields; rebuilds when either changes.
              Consumer(
                builder: (context, ref, _) {
                  final upload = ref.watch(
                    widgetGalleryProvider.select((s) => s.upload),
                  );
                  final offline = ref.watch(
                    widgetGalleryProvider.select((s) => s.uploadOffline),
                  );
                  return AppUploadProgress(
                    title: 'Uploading prescription',
                    progress: upload,
                    offline: offline,
                    onCancel: () {
                      ref.read(widgetGalleryProvider.notifier).cancelUpload();
                      _toast(context, 'Upload cancelled');
                    },
                  );
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: AppSecondaryButton(
                      label: 'Start upload',
                      onSimplePressed: () => ref
                          .read(widgetGalleryProvider.notifier)
                          .startUpload(),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Consumer(
                      builder: (context, ref, _) {
                        final offline = ref.watch(
                          widgetGalleryProvider.select((s) => s.uploadOffline),
                        );
                        return AppOutlineButton(
                          label: offline ? 'Go online' : 'Go offline',
                          onSimplePressed: () => ref
                              .read(widgetGalleryProvider.notifier)
                              .toggleOffline(),
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              // Splash variant: 6 tall, white on brand teal.
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: context.colors.primary,
                  borderRadius: AppRadius.cardRadius,
                ),
                child: Center(
                  child: SizedBox(
                    width: AppSizes.splashBarWidth,
                    child: AppProgressBar(
                      value: 0.65,
                      height: AppSizes.splashBarHeight,
                      color: context.colors.onPrimary,
                      trackColor: context.colors.onPrimary.withValues(
                        alpha: 0.25,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        GalleryDemo(
          name: '5 · Inline dots (loader: AppButtonLoader.dots)',
          usedOn:
              'Small actions: Add to cart (Store home, Product detail, '
              'Search results)',
          child: Column(
            children: [
              AppPrimaryButton(
                label: 'Add to cart',
                icon: AppAssets.icons.cart,
                loader: AppButtonLoader.dots,
                onAsyncPressed: () async {
                  await _fakeApi(1800);
                  if (!context.mounted) return;
                  _toast(context, 'Added to cart');
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              const AppLoadingDots(),
            ],
          ),
        ),
        GalleryDemo(
          name: 'AppScaffold(isLoading: true) + AppIconButton loading',
          usedOn:
              'State · Loading, Checkout, Order placed · header "+" '
              'on My medicines',
          child: Row(
            children: [
              AppIconButton.filled(
                icon: AppAssets.icons.plus,
                onAsyncPressed: () => _fakeApi(1500),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppSecondaryButton(
                  label: 'Show page loader 2s',
                  onSimplePressed: () => ref
                      .read(widgetGalleryProvider.notifier)
                      .withPageLoader(() => _fakeApi(2000)),
                ),
              ),
            ],
          ),
        ),

        // ───────────────────────── BARS ──────────────────────────────
        const GallerySection('Bars'),
        const GalleryDemo(
          name: 'AppBottomNavBar',
          usedOn: 'Home, Today, Medicines, Store home, Orders, Account',
          child: GalleryNote(
            'Shown at the bottom of this page (AppScaffold.bottomBar). '
            'Tap the tabs to switch the active one.',
          ),
        ),
        GalleryDemo(
          name: 'BottomActionBar',
          usedOn:
              'Onboarding (Continue / Next), Add · Scan result / '
              'Schedule / Review, Medicine detail, Dose taken, Cart, Checkout',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              child: Column(
                children: [
                  BottomActionBar(label: 'Continue', onAsyncPressed: _fakeApi),
                  const SizedBox(height: AppSpacing.xs),
                  // Two buttons side by side (Medicine detail).
                  BottomActionBar(
                    child: Row(
                      children: [
                        Expanded(
                          child: AppSecondaryButton(
                            label: 'Edit',
                            onSimplePressed: () => _toast(context, 'Edit'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: AppPrimaryButton(
                            label: 'Reorder',
                            onAsyncPressed: _fakeApi,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        GalleryDemo(
          name: 'AppSvg',
          usedOn: 'All icons (assets/icons via AppAssets.icons)',
          child: Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              for (final icon in [
                AppAssets.icons.home,
                AppAssets.icons.pill,
                AppAssets.icons.store,
                AppAssets.icons.cart,
                AppAssets.icons.heart,
                AppAssets.icons.clock,
                AppAssets.icons.camera,
                AppAssets.icons.droplet,
                AppAssets.icons.activity,
                AppAssets.icons.truck,
              ])
                AppSvg.icon(icon, color: c.primary),
            ],
          ),
        ),
      ],
    );
  }
}

void _noop() {}
