import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// SVG asset with an optional tint.
///
/// The Figma icon set (assets/icons, see `AppAssets.icons`) is drawn with a
/// #0E1B2C stroke; pass [color] to recolour it (e.g. `context.colors.primary`).
class AppSvg extends StatelessWidget {
  const AppSvg({
    super.key,
    required this.asset,
    this.width,
    this.height,
    this.color,
  });

  /// Path to the SVG asset (required).
  final String asset;

  final double? width;
  final double? height;

  /// Optional color tint for the SVG.
  final Color? color;

  /// Square icon helper: `AppSvg.icon(AppAssets.icons.back, size: 22)`.
  const AppSvg.icon(this.asset, {super.key, double size = 24, this.color})
    : width = size,
      height = size;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      asset,
      width: width,
      height: height,
      colorFilter: color != null ? ColorFilter.mode(color!, .srcIn) : null,
      fit: .contain,
    );
  }
}
