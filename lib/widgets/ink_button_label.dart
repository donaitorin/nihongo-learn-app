import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_decorations.dart';
import '../theme/app_text.dart';

/// Dark button face with a trailing arrow. It is not tappable by itself: it
/// sits inside a card that is.
class InkButtonLabel extends StatelessWidget {
  const InkButtonLabel({
    super.key,
    required this.label,
    required this.height,
    required this.fontSize,
    required this.iconSize,
    this.horizontalPadding = 0,
    this.light = false,
  });

  final String label;
  final double height;
  final double fontSize;
  final double iconSize;
  final double horizontalPadding;

  /// White face with an ink border and ink text, for secondary actions.
  final bool light;

  @override
  Widget build(BuildContext context) {
    final foreground = light ? AppColors.ink : AppColors.white;
    return Container(
      height: height,
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      decoration: BoxDecoration(
        color: light ? AppColors.white : AppColors.ink,
        border: light ? AppDecorations.inkBorder : null,
        borderRadius: const BorderRadius.all(Radius.circular(AppRadii.box)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 8,
        children: [
          Text(
            label,
            style: AppText.body(
              fontSize,
              weight: FontWeight.w800,
              color: foreground,
            ),
          ),
          Icon(Icons.arrow_forward_rounded, size: iconSize, color: foreground),
        ],
      ),
    );
  }
}
