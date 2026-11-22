import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_styles.dart';

/// Single selectable pill chip.
///
/// Figma "Category chip": padding 16 / 8, radius full, Text/Label (14 Medium).
/// Selected=On:  fill `brand/primary`, label `text/on-brand`.
/// Selected=Off: fill `bg/card`, border 1 `border/default`, label `text/primary`.
/// Used on: Store home categories ("Pain relief"), My medicines
/// (Active / As needed / Finished), Add · Schedule (Daily / Weekly /
/// As needed), Orders filter.
class AppChoiceChip extends StatelessWidget {
  const AppChoiceChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Semantics(
      button: true,
      selected: isSelected,
      child: GestureDetector(
        behavior: .opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: isSelected ? c.primary : c.bgCard,
            borderRadius: BorderRadius.circular(AppRadius.full),
            border: Border.all(color: isSelected ? c.primary : c.border),
          ),
          child: Text(
            label,
            style: context.text.label.copyWith(
              color: isSelected ? c.onPrimary : c.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Horizontal row of [AppChoiceChip]s, single select (scrolls if it
/// doesn't fit).
///
/// Figma: chips with 8px gap.
/// Used on: My medicines, Add · Schedule, Store home, Orders.
class AppChipRow extends StatelessWidget {
  const AppChipRow({
    super.key,
    required this.options,
    required this.selectedIndex,
    required this.onSelected,
    this.padding = EdgeInsets.zero,
  });

  final List<String> options;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Use `AppSpacing.screenPadding` to let the row scroll edge to edge.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: .horizontal,
      padding: padding,
      child: Row(
        children: [
          for (var i = 0; i < options.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.xs),
            AppChoiceChip(
              label: options[i],
              isSelected: i == selectedIndex,
              onTap: () => onSelected(i),
            ),
          ],
        ],
      ),
    );
  }
}

/// Dose status. Each maps to a symbol + word + colour, never colour alone.
enum DoseStatus { taken, missed, upcoming }

/// Dose status chip.
///
/// Figma "Status chip": fill `bg/muted`, radius full, padding 12 / 6,
/// symbol Text/Body strong (16 SemiBold) → 8px gap → word Text/Label.
///   Taken    ✓  `status/taken`
///   Missed   !  `status/missed`
///   Upcoming ◔  `status/upcoming`
/// Figma note: "Status always pairs icon + word, never colour alone."
/// Used on: Dose card (Home, Today), Medicine detail, Caregiver · Amma.
///
/// Pass [compact] for the inline, background-less version used inside
/// dose rows ("✓ Taken" on Today).
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.status,
    this.label,
    this.compact = false,
  });

  final DoseStatus status;

  /// Overrides the default word (for localisation).
  final String? label;

  /// No background / padding, smaller symbol.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (symbol, word, color) = switch (status) {
      DoseStatus.taken => ('✓', 'Taken', c.statusTaken),
      DoseStatus.missed => ('!', 'Missed', c.statusMissed),
      DoseStatus.upcoming => ('◔', 'Upcoming', c.statusUpcoming),
    };

    final row = Row(
      mainAxisSize: .min,
      children: [
        Text(
          symbol,
          style: (compact ? context.text.label : context.text.bodyStrong)
              .copyWith(color: color),
        ),
        SizedBox(width: compact ? AppSpacing.xxs : AppSpacing.xs),
        Text(
          label ?? word,
          style: (compact ? context.text.caption : context.text.label).copyWith(
            color: color,
          ),
        ),
      ],
    );

    if (compact) return row;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: c.bgMuted,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: row,
    );
  }
}
