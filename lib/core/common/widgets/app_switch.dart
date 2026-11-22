import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

/// Two-state toggle.
///
/// Figma: track 48×28, fully rounded, thumb 22 white circle inset 3px.
///   ON:  track `brand/primary`, thumb sits right
///   OFF: track `border/default`, thumb sits left
/// Used on: Permissions (Notifications, Exact alarms, Camera, Microphone),
/// Add · Schedule ("Remind me to refill"), Reminders, Voice assistant,
/// Privacy and backup, Accessibility (Elder mode, High contrast …).
///
/// Material's Switch adds an outline and thumb-size change that the design
/// doesn't have, so this is a small standalone widget.
class AppSwitch extends StatelessWidget {
  const AppSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final bool enabled;

  static const _trackWidth = 48.0;
  static const _trackHeight = 28.0;
  static const _thumbSize = 22.0;
  static const _inset = 3.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Semantics(
      toggled: value,
      enabled: enabled,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.5,
        child: GestureDetector(
          behavior: .opaque,
          onTap: enabled ? () => onChanged(!value) : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOut,
            width: _trackWidth,
            height: _trackHeight,
            padding: const EdgeInsets.all(_inset),
            decoration: BoxDecoration(
              color: value ? c.primary : c.border,
              borderRadius: BorderRadius.circular(_trackHeight / 2),
            ),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOut,
              alignment: value ? .centerRight : .centerLeft,
              child: Container(
                width: _thumbSize,
                height: _thumbSize,
                decoration: BoxDecoration(
                  color: c.bgCard,
                  shape: .circle,
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadowCard,
                      offset: Offset(0, 1),
                      blurRadius: 2,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
