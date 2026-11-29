import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_decorations.dart';
import '../../theme/app_text.dart';

/// Round avatar of the lesson guide. Decorative: the name is read elsewhere.
class GuideAvatar extends StatelessWidget {
  const GuideAvatar({super.key, required this.glyph, required this.size});

  final String glyph;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.kana,
          shape: BoxShape.circle,
          border: AppDecorations.inkBorder,
        ),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1,
          child: Text(glyph, style: AppText.display(size * 0.46, height: 1)),
        ),
      ),
    );
  }
}
