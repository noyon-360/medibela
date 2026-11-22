import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';

/// Round avatar: photo, or the first letter of the name.
///
/// Figma: circle, fill `brand/primary-soft`, initial Text/Body strong
/// `brand/primary`. Size 40 on Home, 48 on Account / Caregiver · People.
class AppAvatar extends StatelessWidget {
  const AppAvatar({super.key, required this.name, this.image, this.size = 40});

  final String name;

  /// e.g. `NetworkImage(url)`. Shows the initial when null.
  final ImageProvider? image;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final initial = name.trim().isEmpty
        ? '?'
        : name.trim().characters.first.toUpperCase();

    return CircleAvatar(
      radius: size / 2,
      backgroundColor: c.primarySoft,
      backgroundImage: image,
      child: image == null
          ? Text(
              initial,
              style: AppTextStyles.bodyStrong.copyWith(color: c.primary),
            )
          : null,
    );
  }
}
