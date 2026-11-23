# MediBela: project rules

Flutter mobile app (iOS + Android): medicine reminders, health records,
family/caregiver sharing and a pharmacy store, with a voice assistant.
It handles **personal health data**, so treat security and correctness as
first-class requirements.

## 1. Workflow: no code changes until "start coding"

- **Do not create, edit, delete or format any project file until the user
  says "start coding"** (also accept "start coading").
- Before that, only: read code, read Figma, answer questions, explain, and
  propose a plan (files to touch, widgets to reuse, state design, risks).
  Wait for approval.
- "Start coding" applies to the task being discussed. Once it's done, go
  back to plan-only mode for the next task.
- Exceptions: none, unless the user explicitly says so for a specific
  file.

## 2. Figma is the source of truth

File: https://www.figma.com/design/opuGvTv1Xz0CcOpJp0zOOH/MediBela-%E2%80%93-Mobile-App
(fileKey `opuGvTv1Xz0CcOpJp0zOOH`)

| What | node-id |
|---|---|
| Components page (Button, Button · Elder, Search bar, chips, Status chip, Bottom nav, icons…) | `1:3` |
| All screens page | `46:482` |
| 1 Onboarding … 9 States & RTL (sections) | `46:483` … `46:491` |
| 10 · Handoff notes (Device/grid, Type & colour, Components & states, Safety & legal) | `46:492` |
| Loading · Animation (spinner, button loading, skeleton, progress, dots + timing spec) | `71:399` |
| Assistant orb · Animation (listening wave, idle breathing) | `74:125` |
| 11 · Admin dashboard (web, out of scope for this app) | `48:2654` |

Rules:
- Always check the matching Figma frame (get_design_context + screenshot)
  before building or changing a screen. Read the Handoff notes for the
  section.
- **Tokens only, no hard-coded values in widgets:** colours from
  `context.colors` (AppPalette), type from `context.text` (AppTypography:
  the `AppTextStyles` adjusted for the app language), spacing /
  radius / sizes / shadows from `app_dimens.dart`.
- **Localised strings only:** user-facing text comes from
  `context.l10n` (`lib/l10n/app_<code>.arb`, English is the template).
  Add new strings to all six ARB files.
- 3 colour modes (Standard, Elder, High contrast) must all work. Elder =
  bigger text/buttons (`context.isElderMode`), one main action per screen.
- Respect Reduce motion (`context.reduceMotion`): no rotation/pulse/wave.
- Status colour is never used alone: always symbol + word (StatusChip).
- Orange (`accentOffer`) is for offers/refills only.
- 20 pt side margins, 8 pt grid, minimum tap target 44×44.
- Body text contrast 4.5:1 (Standard), 7:1 (Elder / High contrast).
- RTL (Arabic) must lay out correctly: use `EdgeInsetsDirectional` /
  `AlignmentDirectional` where direction matters.
- Safety copy from Figma is mandatory: the app gives no medical advice;
  keep the "Follow your doctor or pharmacist" notes where the design has them.
- If Figma and code disagree, or Figma is unclear, ask, don't guess.

## 3. Code structure and conventions

```
lib/
  main.dart                 AppInitializer → UncontrolledProviderScope → MyApp
  core/
    providers/    app_initializer.dart (start-up), core_provider.dart (services, when needed)
    theme/        AppColors + AppPalette, AppTextStyles, app_dimens, AppTheme, theme_provider.dart
    constants/    assets_const.dart (AppAssets.icons / .img)
    utils/        app_svg.dart
    common/widgets/   shared widgets, exported by widgets.dart
  features/<feature>/
    controller/<feature>_controller.dart   provider + State + Notifier
    screens/<feature>_screen.dart          ConsumerWidget(s)
    widgets/                               feature-only widgets
    models/  repo/                         when data arrives
```

- Style follows the user's earlier project
  (`/Users/noyon/Documents/Flutter/flutter_kaiyaletz`): `App`-prefixed
  widgets, a doc comment on each widget with its Figma spec and the
  "Used on:" screens, one file per widget family, barrel export.
- **Reuse `core/common/widgets` first** (import `widgets.dart`). Add a new
  shared widget only when 2+ screens need it, and add it to the gallery.
- Buttons: `onSimplePressed` (sync) / `onAsyncPressed` (API, built-in
  loader) / `onValidate`. Never wrap a button in a custom loading flag.
- Icons: SVGs in `assets/icons` through `AppAssets.icons` + `AppSvg`.
- Navigation: `AppNav` (`core/utils/navigation.dart`, key wired in
  `main.dart`): `AppNav.to` / `.off` / `.offAll` / `.back`. Call it from
  screens (callbacks, `ref.listen`), never from controllers. Shared widgets
  in `core/common/widgets` keep `Navigator.of(context)` (no app-utils
  dependency; dialogs close through their own context). `AppNav` already
  handles Reduce motion and RTL; don't build routes by hand.
- `features/widget_gallery/` is the living catalogue of every shared
  widget, labelled with the screens that use it. Keep it up to date.

## 4. State management: Riverpod (main), Flutter built-ins (widgets only)

`flutter_riverpod` ^3.4.3, hand-written providers (no code generation),
same style as the user's flutter_kaiyaletz project. Reference
implementation: `features/widget_gallery/` and `core/theme/theme_provider.dart`.

- **Never use `setState`**, anywhere.
- **Start-up:** `main` awaits `AppInitializer.initializeApp()` (returns a
  `ProviderContainer`) and runs `UncontrolledProviderScope`. Async init
  (secure storage, local DB, alarms) goes there, before the first frame.
- **Services / repos:** plain `Provider<T>` in `core/providers/core_provider.dart`
  (or the feature's `repo/`), wired with `ref.watch`, cleaned up with
  `ref.onDispose`. Never global singletons.
- **Feature state:** one file `controller/<feature>_controller.dart`:
  ```dart
  final xxxProvider =
      NotifierProvider.autoDispose<XxxController, XxxState>(XxxController.new);

  @immutable
  class XxxState { final ...; copyWith(...); == / hashCode }

  class XxxController extends Notifier<XxxState> {
    @override
    XxxState build() { ref.onDispose(...); return const XxxState(); }
    void doSomething() => state = state.copyWith(...);
  }
  ```
  - Names: `xxxProvider` + `XxxController` + `XxxState`, always.
  - `.autoDispose` for screen state; keep-alive only for app-wide state
    (session, settings, colour mode). A single-value state (an enum) needs no
    State class (see `themeModeProvider`).
  - State is immutable with value `==`/`hashCode` so no-op updates don't
    rebuild. Note: `x ?? this.x` copyWith can't reset a field to null; use
    a sentinel or a dedicated method when that's needed.
  - Check `ref.mounted` after an `await` before setting `state`.
  - Later, for API data: `AsyncNotifier` + `AsyncValue` (loading / error /
    data) instead of error strings.
- **Screens:** `ConsumerWidget` (`ConsumerStatefulWidget` only to own
  TextEditingController / AnimationController, still no setState).
  - `ref.watch(xxxProvider.select((s) => s.field))` in build: rebuild
    only for what's used. Wrap small changing parts in `Consumer` so big
    lists/layouts aren't rebuilt.
  - `ref.read(xxxProvider.notifier).action()` in callbacks only, never in
    build.
  - `ref.listen` for one-off side effects (snackbar, navigation, dialogs).
    Controllers stay UI-free.
  - After `await` in a callback, check `context.mounted` before using
    `context`.
- **Shared widgets in `core/common/widgets` use Flutter built-ins only**
  (`ValueNotifier` + `ValueListenableBuilder`) for their own internal UI
  state. They must NOT depend on Riverpod; data and callbacks come in
  through constructor parameters.
- **Tests:** wrap in `ProviderScope` (or use a `ProviderContainer` for
  controller unit tests).
- **Guide the user:** when a task touches state, briefly explain the
  choice (which provider type, autoDispose or not, what is watched vs.
  read vs. listened) and the reason.

## 5. Security (health data: assume attackers and bug-bounty hunters)

Follow OWASP MASVS. Before finishing any feature, check:

- **Secrets:** no API keys, tokens or URLs with credentials in source or
  assets. Config via `--dart-define` / build flavours; real secrets stay on
  the server.
- **Storage:** tokens and health data only in encrypted storage
  (Keychain / Keystore via `flutter_secure_storage` or an encrypted DB),
  never in SharedPreferences or plain files. Clear on logout and "Delete all
  my data".
  Every secure-storage key is declared in `KeyConst`
  (`core/constants/key_constants.dart`) in one group: `KeyConst.settings`
  (kept on logout) or `KeyConst.userData` (removed on logout); "Delete all
  my data" removes `KeyConst.all`. No string keys in repos.
- **Network:** HTTPS only (no cleartext; set Android
  `usesCleartextTraffic=false` and keep iOS ATS on); consider certificate
  pinning for the API; timeouts; never trust the client. The server
  checks auth/permissions (e.g. a caregiver may only see people who
  shared with them).
- **Input:** validate and sanitise every user input and every API /
  deep-link / QR / scanned-pack value; never build URLs, SQL or HTML from
  raw input; check uploaded file type and size (prescriptions, records).
- **Logging:** no PII, health data or tokens in logs, analytics or crash
  reports; strip `print`/`debugPrint` noise from release builds.
- **Privacy UI:** hide sensitive screens from the app switcher /
  screenshots where appropriate (records, emergency card); App lock
  (Face ID / passcode) as in the Privacy and backup screen; ask for
  permissions only when needed.
- **WebViews / links:** avoid WebViews; if one is required, restrict
  domains and disable JS bridges. Validate deep links before acting on them.
- **Release:** build with `--obfuscate --split-debug-info`, disable debug
  flags, keep dependencies current (`flutter pub outdated`), and prefer
  well-maintained packages.
- Flag any security risk you notice, even outside the current task.

## 6. Quality checks before saying "done"

- `flutter analyze`: no issues. `flutter test`: passing.
- Checked in Standard, Elder and High contrast, with a large text scale,
  and in RTL where relevant.
- Report honestly what was verified and what wasn't.

## 7. Saved preferences (memory)

Lessons and preferences from earlier sessions live in one file:
@MEMORY.md

Follow them; if one conflicts with the rules above, the rules above win,
and ask the user. When the user teaches a new lasting preference, add a
short entry to `MEMORY.md`.
