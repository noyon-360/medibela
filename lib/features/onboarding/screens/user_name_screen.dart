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
import '../../account/controller/user_name_controller.dart';
import '../../account/repo/profile_repo.dart';
import '../widgets/onboarding_heading.dart';
import 'permissions_screen.dart';

/// Onboarding step 4b: the name the app calls the user. Figma "4b Your
/// name" (197:3000).
///
/// Title → subtitle → "Your first name" field (user icon) → note "It stays
/// on this phone" (Text/Caption, `text/secondary`) → fixed Continue bar.
/// Items are 12 apart. The name is required ([NameValidator]).
///
/// State: [userNameProvider] (app-wide, keep-alive): Home, reminders and
/// Account watch it. The field starts with the saved name, so Back from
/// Permissions keeps it. Continue validates, saves (secure storage) and
/// opens Permissions (pushed, so Back returns here). The typed text stays
/// in this screen's controller until Continue and is never logged.
/// `ConsumerStatefulWidget` only to own the form key and the
/// [TextEditingController] (no setState).
class UserNameScreen extends ConsumerStatefulWidget {
  const UserNameScreen({super.key});

  @override
  ConsumerState<UserNameScreen> createState() => _UserNameScreenState();
}

class _UserNameScreenState extends ConsumerState<UserNameScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: ref.read(userNameProvider));

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool _validate() => _form.currentState?.validate() ?? false;

  Future<void> _continue() async {
    await ref.read(userNameProvider.notifier).save(_name.text);
    if (!mounted) return;
    AppNav.to<void>(const PermissionsScreen());
  }

  /// Keyboard "Done": same as Continue.
  Future<void> _submit() async {
    if (_validate()) await _continue();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final elder = context.isElderMode;

    return AppScaffold(
      bottomBar: BottomActionBar(
        label: l10n.continueButton,
        onValidate: _validate,
        onAsyncPressed: _continue,
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.only(
            top: AppSpacing.screen,
            bottom: AppSpacing.lg,
          ),
          children: [
            OnboardingHeading(
              title: l10n.nameTitle,
              subtitle: l10n.nameSubtitle,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(
              controller: _name,
              hint: l10n.nameHint,
              prefixIcon: AppAssets.icons.user,
              keyboardType: TextInputType.name,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.givenName],
              inputFormatters: [
                LengthLimitingTextInputFormatter(NameValidator.maxLength),
              ],
              onSubmitted: (_) => _submit(),
              validator: (v) => switch (NameValidator.check(v)) {
                null => null,
                NameError.required => l10n.nameRequired,
                NameError.invalid => l10n.nameInvalid,
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.nameNote,
              style: (elder ? context.text.elderLabel : context.text.caption)
                  .copyWith(color: context.colors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
