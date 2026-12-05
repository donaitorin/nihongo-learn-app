import 'package:flutter/material.dart';

import '../../data/kana.dart';
import '../../models/syllabary.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../theme/kana_mark_style.dart';
import '../../widgets/lesson/activity_card.dart';
import '../../widgets/lesson/bump.dart';
import '../../widgets/lesson/kana_tile.dart';
import '../../widgets/lesson/motion.dart';
import '../../widgets/lesson/segmented_control.dart';
import 'activity_scope.dart';

/// One tile and a segmented control (no mark / tenten / maru) that turns a
/// base kana into its marked versions. Gate: both marks tried.
class MarkSelectorActivity extends StatefulWidget {
  const MarkSelectorActivity({
    super.key,
    required this.eyebrow,
    required this.caption,
    required this.variants,
    required this.onComplete,
    this.onPlayKana,
  });

  /// `base` is a romaji id (`ha`); its tenten and maru versions come from the
  /// kana data.
  factory MarkSelectorActivity.fromData(
    Map<String, Object?> data,
    ActivityScope scope,
  ) {
    final base = kanaFor(Syllabary.hiragana, data.string('base'));
    if (base == null) throw FormatException('Unknown kana "${data['base']}"');
    final variants = <KanaMark, Kana>{KanaMark.none: base};
    for (final mark in [KanaMark.tenten, KanaMark.maru]) {
      final kana = kanaWithMark(Syllabary.hiragana, base.romaji, mark);
      if (kana == null) {
        throw FormatException('${base.char} cannot take ${mark.name}');
      }
      variants[mark] = kana;
    }
    return MarkSelectorActivity(
      eyebrow: data.string('eyebrow'),
      caption: data.string('caption'),
      variants: variants,
      onComplete: scope.onComplete,
      onPlayKana: scope.onPlayKana,
    );
  }

  final String eyebrow;

  /// Shown until both marks were tried.
  final String caption;

  /// The kana for each option.
  final Map<KanaMark, Kana> variants;
  final VoidCallback onComplete;
  final ValueChanged<Kana>? onPlayKana;

  @override
  State<MarkSelectorActivity> createState() => _MarkSelectorActivityState();
}

class _MarkSelectorActivityState extends State<MarkSelectorActivity> {
  KanaMark _mark = KanaMark.none;
  final _tried = <KanaMark>{};

  bool get _triedBoth =>
      _tried.contains(KanaMark.tenten) && _tried.contains(KanaMark.maru);

  void _select(KanaMark mark) {
    widget.onPlayKana?.call(widget.variants[mark]!);
    final wasDone = _triedBoth;
    setState(() {
      _mark = mark;
      if (mark != KanaMark.none) _tried.add(mark);
    });
    if (!wasDone && _triedBoth) widget.onComplete();
  }

  String get _doneCaption => [
    for (final mark in KanaMark.values)
      '${widget.variants[mark]!.char} ${widget.variants[mark]!.romaji}',
  ].join(' · ');

  @override
  Widget build(BuildContext context) {
    final kana = widget.variants[_mark]!;
    return ActivityCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(widget.eyebrow, style: AppText.eyebrow()),
          Center(
            child: Bump(
              // Replays the pop when the option changes.
              key: ValueKey(_mark),
              duration: motionDuration(context, 400),
              child: SizedBox(
                width: 104,
                child: KanaTile(
                  char: kana.char,
                  color: _mark.color,
                  height: 112,
                  kanaSize: 56,
                  radius: 20,
                  semanticsLabel: kana.semanticsLabel,
                  footer: Text(
                    kana.romaji,
                    style: AppText.body(15, weight: FontWeight.w800),
                  ),
                ),
              ),
            ),
          ),
          SegmentedControl<KanaMark>(
            semanticsLabel: 'Elegí una marca',
            selected: _mark,
            onSelect: _select,
            fontSize: 13,
            segments: [
              for (final mark in KanaMark.values)
                Segment(
                  value: mark,
                  label: mark == KanaMark.none
                      ? mark.title
                      : '${mark.title} ${mark.glyph}',
                  // "No mark" has no color of its own: it takes the lesson's.
                  color: mark == KanaMark.none ? AppColors.n5 : mark.color,
                  semanticsHint: 'Tocá para escuchar',
                ),
            ],
          ),
          Text(
            _triedBoth ? _doneCaption : widget.caption,
            textAlign: TextAlign.center,
            style: AppText.body(
              12,
              weight: FontWeight.w800,
              color: AppColors.accent,
            ),
          ),
        ],
      ),
    );
  }
}
