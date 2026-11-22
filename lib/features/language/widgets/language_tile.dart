import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/common/widgets/widgets.dart';
import '../../../core/constants/assets_const.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/utils/l10n.dart';
import '../controller/language_controller.dart';
import '../models/app_language.dart';

/// One row of the Language list.
///
/// Figma (29:176): padding 12 / 14, the name in its own script
/// (Text/Body strong) over its name in the app language (Text/Caption,
/// `text/secondary`), and a 22 pt `brand/primary` check on the selected row.
///
/// Watches only "is this row selected", so a tap rebuilds two rows, not the
/// list.
class LanguageTile extends ConsumerWidget {
  const LanguageTile({super.key, required this.language});

  final AppLanguage language;

  static const _padding = EdgeInsets.symmetric(
    horizontal: AppSpacing.sm,
    vertical: 14,
  );
  static const _checkSize = 22.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(
      languagePickerProvider.select((s) => s.selected == language),
    );

    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: AppListTile(
        title: language.nativeName,
        subtitle: language.localizedName(context.l10n),
        padding: _padding,
        showChevron: false,
        trailing: selected
            ? AppSvg.icon(
                AppAssets.icons.check,
                size: _checkSize,
                color: context.colors.primary,
              )
            : null,
        onTap: () => ref.read(languagePickerProvider.notifier).select(language),
      ),
    );
  }
}
