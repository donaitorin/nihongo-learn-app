import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_decorations.dart';
import 'chat_bubbles.dart';
import 'pop_in.dart';

/// Card that holds an interactive activity inside the chat, aligned with the
/// guide's bubbles.
class ActivityCard extends StatelessWidget {
  const ActivityCard({
    super.key,
    required this.child,
    this.color = AppColors.white,
    this.padding = const EdgeInsets.all(12),
  });

  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return PopIn(
      child: Padding(
        padding: const EdgeInsets.only(left: chatIndent),
        child: Container(
          padding: padding,
          decoration: AppDecorations.card(
            color: color,
            radius: AppRadii.activityCard,
            shadows: AppDecorations.hardShadowSmall,
          ),
          child: child,
        ),
      ),
    );
  }
}
