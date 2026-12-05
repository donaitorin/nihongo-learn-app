import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_decorations.dart';

/// 44px white round button with an ink border and an icon.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.semanticsLabel,
    required this.onTap,
    this.iconSize = 20,
    this.ring = false,
  });

  final IconData icon;
  final String semanticsLabel;
  final VoidCallback onTap;
  final double iconSize;

  /// Accent ring while the sound it plays is sounding.
  final bool ring;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticsLabel,
      excludeSemantics: true,
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: ring ? AppDecorations.ringWide : null,
        ),
        child: Material(
          color: AppColors.white,
          shape: const CircleBorder(
            side: BorderSide(
              color: AppColors.ink,
              width: AppDecorations.borderWidth,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox.square(
              dimension: 44,
              child: Icon(icon, size: iconSize, color: AppColors.ink),
            ),
          ),
        ),
      ),
    );
  }
}
