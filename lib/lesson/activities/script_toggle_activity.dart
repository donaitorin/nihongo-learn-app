import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/kana.dart';
import '../../models/syllabary.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_decorations.dart';
import '../../theme/app_text.dart';
import '../../widgets/lesson/activity_card.dart';
import '../../widgets/lesson/kana_tile.dart';
import '../../widgets/lesson/motion.dart';
import '../../widgets/lesson/segmented_control.dart';
import 'activity_scope.dart';

/// The same row of sounds in hiragana or katakana, switched with a segmented
/// control. Gate: switched at least once.
class ScriptToggleActivity extends StatefulWidget {
  const ScriptToggleActivity({
    super.key,
    required this.row,
    required this.caption,
    required this.doneCaption,
    required this.onComplete,
    this.onPlayKana,
  });

  /// [row] holds romaji ids; they are resolved against both kana tables.
  factory ScriptToggleActivity.fromData(
    Map<String, Object?> data,
    ActivityScope scope,
  ) {
    final row = data.strings('row');
    for (final romaji in row) {
      for (final s in Syllabary.values) {
        if (kanaFor(s, romaji) == null) {
          throw FormatException('Unknown kana "$romaji"');
        }
      }
    }
    return ScriptToggleActivity(
      row: row,
      caption: data.string('caption'),
      doneCaption: data.string('doneCaption'),
      onComplete: scope.onComplete,
      onPlayKana: scope.onPlayKana,
    );
  }

  final List<String> row;
  final String caption;
  final String doneCaption;
  final VoidCallback onComplete;
  final ValueChanged<Kana>? onPlayKana;

  @override
  State<ScriptToggleActivity> createState() => _ScriptToggleActivityState();
}

class _ScriptToggleActivityState extends State<ScriptToggleActivity> {
  Syllabary _mode = Syllabary.hiragana;
  bool _toggled = false;

  void _select(Syllabary mode) {
    if (mode == _mode) return;
    setState(() {
      _mode = mode;
      _toggled = true;
    });
    widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    return ActivityCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          SegmentedControl<Syllabary>(
            semanticsLabel: 'Elegí silabario',
            selected: _mode,
            onSelect: _select,
            segments: [
              for (final s in Syllabary.values)
                Segment(
                  value: s,
                  label: '${s.japaneseName} ${s.title}',
                  color: s.color,
                ),
            ],
          ),
          // The key restarts the flip of every tile on each switch.
          Row(
            key: ValueKey(_mode),
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              for (var i = 0; i < widget.row.length; i++)
                Expanded(
                  child: _FlipTile(
                    index: i,
                    romaji: widget.row[i],
                    mode: _mode,
                  ),
                ),
            ],
          ),
          Text(
            _toggled ? widget.doneCaption : widget.caption,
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

/// Kana tile that flips in from the top, staggered by [index].
class _FlipTile extends StatelessWidget {
  const _FlipTile({
    required this.index,
    required this.romaji,
    required this.mode,
  });

  final int index;
  final String romaji;
  final Syllabary mode;

  @override
  Widget build(BuildContext context) {
    final kana = kanaFor(mode, romaji)!;
    final stagger = 60 * index;
    final total = motionDuration(context, 450 + stagger);
    final tile = Column(
      spacing: 3,
      children: [
        KanaTile(
          char: kana.char,
          color: mode.color,
          height: 50,
          kanaSize: 28,
          semanticsLabel: kana.semanticsLabel,
          radius: AppRadii.tile,
        ),
        ExcludeSemantics(
          child: Text(romaji, style: AppText.body(13, weight: FontWeight.w800)),
        ),
      ],
    );
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      builder: (context, t, child) {
        final span = 450 + stagger;
        final local = Curves.easeOut.transform(
          ((t * span - stagger) / 450).clamp(0.0, 1.0),
        );
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.002)
            ..rotateX((1 - local) * math.pi / 2),
          child: child,
        );
      },
      child: tile,
    );
  }
}
