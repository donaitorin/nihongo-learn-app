import 'package:flutter/material.dart';

import '../data/kana.dart';
import '../services/audio_service.dart';
import '../theme/app_decorations.dart';
import '../theme/app_text.dart';
import 'lesson/motion.dart';

/// One tappable table cell. Plays the pronunciation and bounces; while
/// [highlighted] it wears a ring in the accent color.
class KanaCell extends StatefulWidget {
  const KanaCell({
    super.key,
    required this.kana,
    required this.color,
    required this.audioService,
    this.highlighted = false,
    this.onTap,
  });

  final Kana kana;
  final Color color;
  final AudioService audioService;

  /// Whether the ring is shown. The screen decides how long: it clears it
  /// after a while or when another cell is tapped.
  final bool highlighted;

  /// Called on every tap, before the audio starts.
  final VoidCallback? onTap;

  @override
  State<KanaCell> createState() => _KanaCellState();
}

class _KanaCellState extends State<KanaCell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounce = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 350),
  );

  // Press bounce: shrink, overshoot, settle.
  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.9), weight: 35),
    TweenSequenceItem(tween: Tween(begin: 0.9, end: 1.06), weight: 35),
    TweenSequenceItem(tween: Tween(begin: 1.06, end: 1.0), weight: 30),
  ]).animate(CurvedAnimation(parent: _bounce, curve: Curves.easeOut));

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  void _onTap() {
    widget.onTap?.call();
    // Reduced motion keeps the ring and drops the bounce.
    if (!reducedMotionOf(context)) _bounce.forward(from: 0);
    widget.audioService.play(widget.kana.audioPath);
  }

  @override
  Widget build(BuildContext context) {
    final kana = widget.kana;
    return Semantics(
      button: true,
      label: kana.semanticsLabel,
      excludeSemantics: true,
      onTap: _onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _onTap,
        child: ScaleTransition(
          scale: _scale,
          child: DecoratedBox(
            decoration: AppDecorations.card(
              color: widget.color,
              radius: AppRadii.box,
              shadows: widget.highlighted ? AppDecorations.ring : null,
            ),
            // The cell height is fixed by the design, so text must not grow with
            // the system text scale.
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 1,
                children: [
                  Text(kana.char, style: AppText.kana(27)),
                  Text(
                    kana.romaji,
                    style: AppText.body(
                      11,
                      weight: FontWeight.w800,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
