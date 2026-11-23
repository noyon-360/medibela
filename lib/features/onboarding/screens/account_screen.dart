import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/common/widgets/widgets.dart';
import '../../../core/constants/assets_const.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/l10n.dart';
import '../../../core/utils/navigation.dart';
import '../../widget_gallery/screens/widget_gallery_screen.dart';
import '../controller/account_controller.dart';
import '../repo/auth_repo.dart';
import '../widgets/onboarding_heading.dart';

/// Onboarding step 8, the last one: create an account or stay offline.
/// Figma "8 Account" (29:546).
///
/// Title → subtitle → "Email or phone number" and "Password" fields →
/// Create account → "or continue with" divider → Google | Apple → fixed
/// "Skip, use offline" bar (outline). Items are 12 apart.
///
/// There is no backend yet, so Create account / Google / Apple go through
/// the stub [AuthRepo] and show "not available yet". "Skip, use offline"
/// finishes onboarding (saved, so the next launch opens Home).
///
/// State: [accountProvider] (autoDispose) = the sign-up running now; the
/// screen watches it to turn the other buttons off meanwhile. The typed
/// email / phone and password stay in this screen's text controllers and
/// are never put in provider state or logged.
/// `ConsumerStatefulWidget` only to own the form key and the
/// [TextEditingController]s (no setState).
class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  final _form = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final running = ref.watch(accountProvider);
    final notifier = ref.read(accountProvider.notifier);

    /// While one sign-up runs, every other button is off. The running one
    /// keeps its handler so its loader stays.
    Future<void> Function()? action(
      AuthMethod? method,
      Future<AccountOutcome> Function() run,
    ) {
      if (running != null && running != method) return null;
      return () async => _handle(await run());
    }

    return AppScaffold(
      bottomBar: BottomActionBar(
        child: AppOutlineButton(
          label: l10n.accountSkip,
          onAsyncPressed: action(null, notifier.skip),
        ),
      ),
      body: Form(
        key: _form,
        child: AutofillGroup(
          child: ListView(
            padding: const EdgeInsets.only(
              top: AppSpacing.screen,
              bottom: AppSpacing.lg,
            ),
            children: [
              OnboardingHeading(
                title: l10n.accountTitle,
                subtitle: l10n.accountSubtitle,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                controller: _identifier,
                hint: l10n.accountIdentifierHint,
                prefixIcon: AppAssets.icons.mail,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [
                  AutofillHints.email,
                  AutofillHints.telephoneNumber,
                ],
                inputFormatters: [
                  LengthLimitingTextInputFormatter(
                    AccountValidator.maxIdentifierLength,
                  ),
                ],
                validator: (v) => switch (AccountValidator.identifier(v)) {
                  null => null,
                  IdentifierError.required => l10n.accountIdentifierRequired,
                  IdentifierError.invalid => l10n.accountIdentifierInvalid,
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                controller: _password,
                hint: l10n.accountPasswordHint,
                prefixIcon: AppAssets.icons.lock,
                isPassword: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                inputFormatters: [
                  LengthLimitingTextInputFormatter(
                    AccountValidator.maxPasswordLength,
                  ),
                ],
                validator: (v) => switch (AccountValidator.password(v)) {
                  null => null,
                  PasswordError.required => l10n.accountPasswordRequired,
                  PasswordError.tooShort => l10n.accountPasswordTooShort(
                    AccountValidator.minPasswordLength,
                  ),
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              AppPrimaryButton(
                label: l10n.accountCreate,
                onValidate: () => _form.currentState?.validate() ?? false,
                onAsyncPressed: action(
                  AuthMethod.password,
                  () => notifier.createAccount(
                    identifier: _identifier.text,
                    password: _password.text,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              // "──── or continue with ────": one line behind the label, so
              // a long translation or large text wraps instead of
              // overflowing (a Row can't shrink the label).
              Stack(
                alignment: Alignment.center,
                children: [
                  Divider(height: 1, color: c.border),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    child: ColoredBox(
                      color: c.bgApp,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                        ),
                        child: Text(
                          l10n.accountOrContinueWith,
                          textAlign: TextAlign.center,
                          style: context.text.caption.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  for (final (i, (method, label)) in [
                    (AuthMethod.google, l10n.accountGoogle),
                    (AuthMethod.apple, l10n.accountApple),
                  ].indexed) ...[
                    if (i > 0) const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: AppOutlineButton(
                        label: label,
                        onAsyncPressed: action(
                          method,
                          () => notifier.signInWith(method),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handle(AccountOutcome outcome) {
    if (!mounted) return;
    switch (outcome) {
      case AccountOutcome.done:
        _openHome();
      case AccountOutcome.unavailable:
        _message(context.l10n.accountUnavailable);
      case AccountOutcome.failed:
        _message(context.l10n.accountFailed);
      case AccountOutcome.ignored:
        break;
    }
  }

  void _message(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  /// Onboarding is over: nothing to go back to.
  ///
  /// TODO(routes): open Home when it's built; the widget gallery stands in
  /// until then.
  static void _openHome() => AppNav.offAll<void>(const WidgetGalleryScreen());
}
