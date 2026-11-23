import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/common/widgets/widgets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/l10n.dart';
import '../controller/user_type_controller.dart';
import '../models/user_type.dart';

/// One card on "4 Who is it for" (29:336 / 29:345 / 29:356).
///
/// [AppCard] (padding 16, radius 16, at least 100 tall) → 52 icon square
/// (radius 16, 24 icon) → 14 gap → title Text/Body strong over subtitle
/// Text/Caption `text/secondary`.
/// Selected: 2 pt `brand/primary` border, square filled `brand/primary`
/// with a `text/on-brand` icon. Not selected: `brand/primary-soft` square,
/// `brand/primary` icon.
///
/// Layout fix agreed with the user: Figma's icon block fills half the card
/// and cuts the subtitle; here the square is 52 wide and the text wraps.
///
/// Watches only "is this card selected", so a tap rebuilds two cards.
class UserTypeCard extends ConsumerWidget {
  const UserTypeCard({super.key, required this.type});

  final UserType type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(userTypeProvider.select((t) => t == type));
    final c = context.colors;
    final l10n = context.l10n;
    final elder = context.isElderMode;

    return MergeSemantics(
      child: Semantics(
        selected: selected,
        inMutuallyExclusiveGroup: true,
        button: true,
        child: AppCard(
          selected: selected,
          onTap: () => ref.read(userTypeProvider.notifier).select(type),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSizes.choiceCardMinHeight - 2 * AppSpacing.md,
            ),
            child: Row(
              children: [
                Container(
                  width: AppSizes.choiceIconBox,
                  height: AppSizes.choiceIconBox,
                  alignment: .center,
                  decoration: BoxDecoration(
                    color: selected ? c.primary : c.primarySoft,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: AppSvg.icon(
                    type.icon,
                    size: AppSizes.choiceIcon,
                    color: selected ? c.onPrimary : c.primary,
                  ),
                ),
                const SizedBox(width: AppSizes.choiceGap),
                Expanded(
                  child: Column(
                    mainAxisSize: .min,
                    crossAxisAlignment: .start,
                    children: [
                      Text(
                        type.title(l10n),
                        style:
                            (elder
                                    ? context.text.elderStrong
                                    : context.text.bodyStrong)
                                .copyWith(color: c.textPrimary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        type.body(l10n),
                        style:
                            (elder
                                    ? context.text.elderLabel
                                    : context.text.caption)
                                .copyWith(color: c.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
