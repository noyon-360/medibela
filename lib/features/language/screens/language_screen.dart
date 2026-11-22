import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/common/widgets/widgets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/l10n.dart';
import '../../../core/utils/navigation.dart';
import '../../intro/screens/intro_screen.dart';
import '../controller/language_controller.dart';
import '../models/app_language.dart';
import '../widgets/language_tile.dart';

/// Onboarding step 2: choose the app language. Figma "2 Language" (29:147).
///
/// Title → subtitle → "Search language" bar → card of languages (each in its
/// own script) → fixed Continue bar. English is selected by default.
///
/// State: [languagePickerProvider] (autoDispose) holds the highlighted row
/// and search text; Continue applies it to the app-wide [languageProvider]
/// (saved in secure storage), which switches the locale, fonts and text
/// direction at once.
class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final elder = context.isElderMode;

    return AppScaffold(
      bottomBar: BottomActionBar(
        label: l10n.continueButton,
        onAsyncPressed: () => _continue(ref),
      ),
      body: ListView(
        padding: const EdgeInsets.only(
          top: AppSpacing.screen,
          bottom: AppSpacing.lg,
        ),
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.languageTitle,
              style: elder ? context.text.elderTitle : context.text.title,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.languageSubtitle,
            style: (elder ? context.text.elderBody : context.text.body)
                .copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: AppSpacing.sm),
          // The mic (voice search) is hidden until the assistant exists.
          AppSearchField(
            hint: l10n.languageSearchHint,
            onChanged: (q) =>
                ref.read(languagePickerProvider.notifier).search(q),
          ),
          const SizedBox(height: AppSpacing.sm),
          const _LanguageList(),
        ],
      ),
    );
  }

  Future<void> _continue(WidgetRef ref) async {
    await ref.read(languagePickerProvider.notifier).confirm();
    AppNav.off<void>(const IntroScreen());
  }
}

/// The card of languages, filtered by the search text. Rebuilds only when
/// the query changes; each row watches its own selected state.
class _LanguageList extends ConsumerWidget {
  const _LanguageList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(languagePickerProvider.select((s) => s.query));
    final l10n = context.l10n;
    final matches = [
      for (final l in AppLanguage.values)
        if (l.matches(query, localized: l.localizedName(l10n))) l,
    ];

    if (matches.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: Semantics(
          liveRegion: true,
          child: Text(
            l10n.languageNoResults,
            textAlign: TextAlign.center,
            style: context.text.body.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ),
      );
    }

    return AppCardGroup(
      children: [for (final l in matches) LanguageTile(language: l)],
    );
  }
}
