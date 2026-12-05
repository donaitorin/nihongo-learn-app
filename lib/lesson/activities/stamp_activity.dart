import 'package:flutter/material.dart';

import '../../data/kana.dart';
import '../../models/syllabary.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_decorations.dart';
import '../../theme/app_text.dart';
import '../../theme/kana_mark_style.dart';
import '../../widgets/lesson/activity_card.dart';
import '../../widgets/lesson/motion.dart';
import '../../widgets/lesson/pop_in.dart';
import 'activity_scope.dart';

/// A base kana and a button that stamps a mark onto it: the mark drops onto
/// the tile's top-right corner and the tile turns into the marked kana.
/// Gate: stamped.
class StampActivity extends StatefulWidget {
  const StampActivity({
    super.key,
    required this.eyebrow,
    required this.buttonLabel,
    required this.base,
    required this.result,
    required this.onComplete,
    this.onPlayKana,
  });

  /// `base` is a romaji id (`ka`) and `mark` a [KanaMark] id (`tenten`); the
  /// result is looked up in the kana data.
  factory StampActivity.fromData(
    Map<String, Object?> data,
    ActivityScope scope,
  ) {
    final base = kanaFor(Syllabary.hiragana, data.string('base'));
    if (base == null) throw FormatException('Unknown kana "${data['base']}"');
    final mark = KanaMark.parse(data.string('mark'));
    final result = kanaWithMark(Syllabary.hiragana, base.romaji, mark);
    if (result == null) {
      throw FormatException('${base.char} cannot take ${mark.name}');
    }
    return StampActivity(
      eyebrow: data.string('eyebrow'),
      buttonLabel: data.string('button'),
      base: base,
      result: result,
      onComplete: scope.onComplete,
      onPlayKana: scope.onPlayKana,
    );
  }

  final String eyebrow;
  final String buttonLabel;
  final Kana base;

  /// The marked kana; its [Kana.mark] is the mark being stamped.
  final Kana result;
  final VoidCallback onComplete;
  final ValueChanged<Kana>? onPlayKana;

  @override
  State<StampActivity> createState() => _StampActivityState();
}

class _StampActivityState extends State<StampActivity> {
  bool _stamped = false;

  void _stamp() {
    if (_stamped) return;
    setState(() => _stamped = true);
    widget.onPlayKana?.call(widget.result);
    widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    final base = widget.base;
    final result = widget.result;
    final mark = result.mark;
    return ActivityCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(widget.eyebrow, style: AppText.eyebrow()),
          Center(
            child: _stamped
                ? _StampStage(
                    base: base,
                    result: result,
                    duration: motionDuration(context, 1100),
                  )
                : _StampTile(kana: base, color: AppColors.white),
          ),
          if (!_stamped)
            _StampButton(label: widget.buttonLabel, onTap: _stamp)
          else
            PopIn(
              delay: const Duration(milliseconds: 800),
              child: Text(
                '${base.char} + ${mark.glyph} = ${result.char} · '
                '${base.romaji} → ${result.romaji}',
                textAlign: TextAlign.center,
                style: AppText.body(
                  13,
                  weight: FontWeight.w800,
                  color: AppColors.accent,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

const double _tileWidth = 104;
const double _tileHeight = 112;

class _StampTile extends StatelessWidget {
  const _StampTile({required this.kana, required this.color});

  final Kana kana;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: kana.semanticsLabel,
      excludeSemantics: true,
      child: Container(
        width: _tileWidth,
        height: _tileHeight,
        decoration: AppDecorations.card(color: color, radius: 20),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(kana.char, style: AppText.kana(56).copyWith(height: 1)),
              Text(
                kana.romaji,
                style: AppText.body(15, weight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Base tile fading out, marked tile fading in, mark dropping on top.
class _StampStage extends StatelessWidget {
  const _StampStage({
    required this.base,
    required this.result,
    required this.duration,
  });

  final Kana base;
  final Kana result;
  final Duration duration;

  // Phases of the animation, as fractions of [duration].
  static double _phase(double t, double from, double to) =>
      ((t - from) / (to - from)).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final done = duration == Duration.zero;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: SizedBox(
        width: _tileWidth,
        height: _tileHeight,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: done ? 1 : 0, end: 1),
          duration: duration,
          builder: (context, t, _) {
            final fadeOut = 1 - _phase(t, 0.48, 0.66);
            final fadeIn = _phase(t, 0.5, 0.76);
            final scaleIn = t < 0.76
                ? 0.8 + 0.3 * fadeIn
                : 1.1 - 0.1 * _phase(t, 0.76, 1);
            final drop = Curves.easeOut.transform(_phase(t, 0, 0.45));
            final markOpacity = t < 0.72 ? drop : 1 - _phase(t, 0.72, 1);
            return Stack(
              clipBehavior: Clip.none,
              children: [
                if (fadeOut > 0)
                  Opacity(
                    opacity: fadeOut,
                    child: _StampTile(kana: base, color: AppColors.white),
                  ),
                Opacity(
                  opacity: fadeIn,
                  child: Transform.scale(
                    scale: scaleIn,
                    child: _StampTile(kana: result, color: result.mark.color),
                  ),
                ),
                if (!done && markOpacity > 0)
                  Positioned(
                    right: 8,
                    top: 2,
                    child: ExcludeSemantics(
                      child: Opacity(
                        opacity: markOpacity,
                        child: Transform.translate(
                          offset: Offset(18 * (1 - drop), -46 * (1 - drop)),
                          child: Transform.rotate(
                            angle: 0.42 * (1 - drop),
                            child: Transform.scale(
                              scale: 1 + 0.7 * (1 - drop),
                              child: Text(
                                result.mark.glyph,
                                style: AppText.kana(
                                  40,
                                ).copyWith(height: 1, color: AppColors.accent),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StampButton extends StatelessWidget {
  const _StampButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 46),
        decoration: BoxDecoration(
          color: AppColors.ink,
          borderRadius: BorderRadius.circular(AppRadii.box),
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: AppText.body(
                    14,
                    weight: FontWeight.w800,
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
