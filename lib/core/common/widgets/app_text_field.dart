import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../constants/assets_const.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/app_svg.dart';

/// Text input, with an optional label above.
///
/// Figma (8 Account → "Email or phone number", "Password"): fill `bg/card`,
/// border 1 `border/default` (focused 2 `brand/primary`), radius 14,
/// padding 16 / 14, icon 20 → 12px gap → Text/Body (16 Regular),
/// placeholder `text/secondary`.
/// Optional label: Text/Label (14 Medium) → 8px gap → field.
/// Used on: Your name, Account, Add · Scan result (edit fields), Add record,
/// Edit emergency card, Caregiver · Invite, Checkout (address).
///
/// The validation error renders as a plain flush-left [Text] below the
/// field (via a [FormField] wrapper) instead of [InputDecoration.errorText],
/// which Flutter always indents to match the input's content padding.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.focusNode,
    this.isPassword = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.maxLines = 1,
    this.minLines,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.enabled = true,
    this.readOnly = false,
    this.prefixIcon,
    this.suffix,
    this.inputFormatters,
    this.autofillHints,
    this.width,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
  });

  final String? label;
  final String? hint;
  final TextEditingController? controller;
  final FocusNode? focusNode;

  /// Hides the text and shows the eye toggle.
  final bool isPassword;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;

  /// e.g. [TextCapitalization.words] for names (Your name).
  final TextCapitalization textCapitalization;

  /// Use > 1 for multiline fields (Add record "Notes").
  final int maxLines;
  final int? minLines;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// Useful with [readOnly] for date / time pickers.
  final VoidCallback? onTap;
  final bool enabled;
  final bool readOnly;

  /// SVG asset path from `AppAssets.icons` (e.g. `mail`, `lock`, `phone`).
  final String? prefixIcon;

  /// Trailing widget. Ignored when [isPassword] is true (the eye toggle is
  /// used instead).
  final Widget? suffix;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;

  /// Fixed width. Leave null to fill the available width.
  final double? width;

  final AutovalidateMode autovalidateMode;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

/// Only owns the eye-toggle notifier's lifecycle. No setState.
class _AppTextFieldState extends State<AppTextField> {
  /// Password hidden? Only the TextField listens to it.
  late final ValueNotifier<bool> _obscure = ValueNotifier(widget.isPassword);

  @override
  void dispose() {
    _obscure.dispose();
    super.dispose();
  }

  void _toggleObscure() => _obscure.value = !_obscure.value;

  OutlineInputBorder _border(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: AppRadius.cardRadius,
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final multiline = !widget.isPassword && widget.maxLines > 1;

    Widget? suffixFor(bool obscure) => widget.isPassword
        ? InkResponse(
            onTap: _toggleObscure,
            radius: 20,
            child: Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.xs,
                right: AppSpacing.md,
              ),
              child: Opacity(
                opacity: obscure ? 0.6 : 1,
                child: AppSvg.icon(
                  AppAssets.icons.eye,
                  size: 20,
                  color: obscure ? c.textSecondary : c.primary,
                ),
              ),
            ),
          )
        : widget.suffix == null
        ? null
        : Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: widget.suffix,
          );

    final field = FormField<String>(
      initialValue: widget.controller?.text ?? '',
      validator: widget.validator,
      autovalidateMode: widget.autovalidateMode,
      builder: (state) {
        final hasError = state.hasError;

        return Column(
          mainAxisSize: .min,
          crossAxisAlignment: .start,
          children: [
            ValueListenableBuilder(
              valueListenable: _obscure,
              builder: (context, obscure, _) => TextField(
                controller: widget.controller,
                focusNode: widget.focusNode,
                obscureText: obscure,
                keyboardType: widget.isPassword
                    ? .visiblePassword
                    : (widget.keyboardType ?? (multiline ? .multiline : .text)),
                textInputAction: widget.textInputAction,
                textCapitalization: widget.textCapitalization,
                maxLines: widget.isPassword ? 1 : widget.maxLines,
                minLines: widget.minLines,
                onChanged: (value) {
                  state.didChange(value);
                  widget.onChanged?.call(value);
                },
                onSubmitted: widget.onSubmitted,
                onTap: widget.onTap,
                enabled: widget.enabled,
                readOnly: widget.readOnly,
                inputFormatters: widget.inputFormatters,
                autofillHints: widget.autofillHints,
                cursorColor: c.primary,
                style: context.text.body.copyWith(color: c.textPrimary),
                decoration: InputDecoration(
                  isDense: true,
                  filled: true,
                  fillColor: widget.enabled ? c.bgCard : c.bgMuted,
                  hintText: widget.hint,
                  hintStyle: context.text.body.copyWith(color: c.textSecondary),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: 14,
                  ),
                  prefixIcon: widget.prefixIcon == null
                      ? null
                      : Padding(
                          padding: const EdgeInsets.only(
                            left: AppSpacing.md,
                            right: AppSpacing.sm,
                          ),
                          child: AppSvg.icon(
                            widget.prefixIcon!,
                            size: 20,
                            color: c.textSecondary,
                          ),
                        ),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 20,
                    minHeight: 20,
                  ),
                  suffixIcon: suffixFor(obscure),
                  suffixIconConstraints: const BoxConstraints(
                    minWidth: 20,
                    minHeight: 20,
                  ),
                  enabledBorder: _border(hasError ? c.statusMissed : c.border),
                  disabledBorder: _border(c.border),
                  focusedBorder: _border(
                    hasError ? c.statusMissed : c.primary,
                    width: 2,
                  ),
                ),
              ),
            ),
            if (hasError) ...[
              const SizedBox(height: 6),
              Text(
                state.errorText!,
                style: context.text.caption.copyWith(color: c.statusMissed),
              ),
            ],
          ],
        );
      },
    );

    final content = Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: context.text.label.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        field,
      ],
    );

    return widget.width == null
        ? content
        : SizedBox(width: widget.width, child: content);
  }
}
