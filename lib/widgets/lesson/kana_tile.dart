import 'package:flutter/material.dart';

import '../../theme/app_decorations.dart';
import '../../theme/app_text.dart';

/// A kana in a bordered tile with an optional [footer] (romaji, "?").
///
/// Tappable when [onTap] is set. The height is fixed by the design, so text
/// does not grow with the system text scale inside it.
class KanaTile extends StatelessWidget {
  const KanaTile({
    super.key,
    required this.char,
    required this.color,
    required this.height,
    required this.kanaSize,
    required this.semanticsLabel,
    this.footer,
    this.onTap,
    this.semanticsHint,
    this.radius = AppRadii.box,
  });

  final String char;
  final Color color;
  final double height;
  final double kanaSize;
  final String semanticsLabel;

  /// Announced after the label, for tiles that play a sound.
  final String? semanticsHint;
  final Widget? footer;
  final VoidCallback? onTap;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      height: height,
      width: double.infinity,
      decoration: AppDecorations.card(color: color, radius: radius),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 2,
              children: [
                Text(char, style: AppText.kana(kanaSize)),
                ?footer,
              ],
            ),
          ),
        ),
      ),
    );
    return Semantics(
      button: onTap != null,
      label: semanticsLabel,
      hint: onTap == null ? null : semanticsHint,
      excludeSemantics: true,
      onTap: onTap,
      child: tile,
    );
  }
}
