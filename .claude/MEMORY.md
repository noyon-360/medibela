# MediBela: saved preferences

Lasting preferences the user has taught Claude. One entry per topic:
the rule, then **Why** and **How to apply**.

## Theme code follows the flutter_kaiyaletz pattern
Use `/Users/noyon/Documents/Flutter/flutter_kaiyaletz/lib/core/theme` as the
reference: `AppColors` static consts with doc comments saying which Figma
screens use each colour, `AppFonts` + `AppTextStyles` static TextStyles,
and `AppTheme` building ThemeData with M3 surface tints turned off. Fonts
are bundled TTFs in `assets/fonts`, not google_fonts.
- **Why:** the user asked for MediBela's theme to match "this coding system".
- **How to apply:** keep this structure for theme/token work. MediBela adds
  the `AppPalette` ThemeExtension (`context.colors`) for the Standard /
  Elder / High contrast modes.

## Shared widgets follow the flutter_kaiyaletz common/widgets style
One file per widget family, `App`-prefixed classes, a doc comment with the
Figma spec and "Used on:" screens, a `widgets.dart` barrel, SVG icons via
`AppSvg` + `AppAssets.icons`. Buttons keep the `onSimplePressed` /
`onAsyncPressed` / `onValidate` API. For loading, the user chose the Figma
"Loading · Animation" spec over the old shrink-to-square animation: the
button keeps its size and shows a ring spinner + optional `loadingLabel`
(300 ms delay, 500 ms minimum, stop on a whole turn).
- **Why:** the user wanted the widgets "super friendly" with their previous
  project, especially app_buttons.
- **How to apply:** match this API and doc style for new shared widgets;
  read colours from `context.colors`. When the Figma spec and the old
  project disagree, ask which one to follow.

## Navigation goes through AppNav
Use the user's `AppNav` helper (`core/utils/navigation.dart`, GetX-style
`to` / `off` / `offAll` / `back` on a global navigator key) for screen
navigation. The iOS-style push (`cupertino: true`) stays the default on
Android too. Reduce motion and RTL mirroring were added inside `AppNav`.
- **Why:** the user asked to "use this navigation in this project" and
  chose to keep the Cupertino push on both platforms.
- **How to apply:** screens call `AppNav` from callbacks / `ref.listen`;
  controllers never navigate; shared widgets keep `Navigator.of(context)`.

## State management: Riverpod is the main one, no setState anywhere
Riverpod is the app's main state management (screens, features, app-wide
state). Flutter's built-in `ValueNotifier` / `ValueListenableBuilder` is
fine **inside shared widgets** for their own internal UI state. `setState`
is never used.
- **Why:** the user said their main state management is Riverpod, and that
  Flutter's default tools are fine within widgets.
- **How to apply:** follow CLAUDE.md §4 (the user's flutter_kaiyaletz
  pattern: hand-written `NotifierProvider(.autoDispose)` + immutable State +
  copyWith in `features/<x>/controller/`, `AppInitializer` +
  `UncontrolledProviderScope`), plus the improvements the user approved:
  `.select`, value equality, `ref.listen` for side effects, consistent
  names. Reference: `features/widget_gallery/`. `core/common/widgets` →
  ValueNotifier internally, no Riverpod dependency.

## Localisation and fonts
Six launch languages: English, Bangla, Arabic, Hindi, Spanish, French
(`AppLanguage`). Plus Jakarta Sans for Latin; Noto Sans Bengali /
Devanagari / Arabic as bundled fallbacks (never downloaded at runtime,
offline-first; fonts only for launch languages). Bangla, Hindi, Arabic:
line height 1.6; Bangla and Hindi +1 px (≤ 14 pt) / +2 px, +3 px in Elder;
no letter spacing or italic for these scripts. Arabic is right-to-left.
Language names always in their own script. Digits default to 0–9 (Bangla
digits only as a future setting). The chosen language is saved in
`flutter_secure_storage` and defaults to English.
- **Why:** the user's localisation rules (readability of medicine text,
  marks clipped at Latin line heights, offline users).
- **How to apply:** use `context.text` and `context.l10n` in widgets;
  new languages need an ARB file, an `AppLanguage` value and, for a new
  script, a bundled font + `AppFonts.fallbackFor` entry.

## Secure-storage keys live in KeyConst
Every key written to secure storage is a constant in
`lib/core/constants/key_constants.dart` (`KeyConst`), listed in one group:
`settings` (device settings, kept on logout) or `userData` (signed-in
user, removed on logout). `all` = both, removed by "Delete all my data".
Repos use `KeyConst.x`, never string literals.
- **Why:** the user wants all secure keys in one place: a typo can't
  create a second key, and "Delete all my data" can find every key.
- **How to apply:** when a feature saves something new (colour mode,
  tokens…), add the key to `KeyConst` and to the right group first.
