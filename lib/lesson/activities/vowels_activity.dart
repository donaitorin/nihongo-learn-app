import 'package:flutter/material.dart';

import '../../data/kana.dart';
import '../../models/syllabary.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/lesson/activity_card.dart';
import '../../widgets/lesson/bump.dart';
import '../../widgets/lesson/kana_tile.dart';
import '../../widgets/lesson/motion.dart';
import 'activity_scope.dart';

/// Row of kana to tap: each reveals its romaji. Gate: all were seen.
class VowelsActivity extends StatefulWidget {
  const VowelsActivity({
    super.key,
    required this.title,
    required this.caption,
    required this.kana,
    required this.onComplete,
    this.onPlayKana,
  });

  factory VowelsActivity.fromData(
    Map<String, Object?> data,
    ActivityScope scope,
  ) {
    final kana = [
      for (final romaji in data.strings('kana'))
        kanaFor(Syllabary.hiragana, romaji) ??
            (throw FormatException('Unknown kana "$romaji"')),
    ];
    return VowelsActivity(
      title: data.string('title'),
      caption: data.string('caption'),
      kana: kana,
      onComplete: scope.onComplete,
      onPlayKana: scope.onPlayKana,
    );
  }

  final String title;
  final String caption;
  final List<Kana> kana;
  final VoidCallback onComplete;
  final ValueChanged<Kana>? onPlayKana;

  @override
  State<VowelsActivity> createState() => _VowelsActivityState();
}

class _VowelsActivityState extends State<VowelsActivity> {
  final _seen = <String>{};

  void _tap(Kana kana) {
    widget.onPlayKana?.call(kana);
    if (_seen.contains(kana.romaji)) return;
    setState(() => _seen.add(kana.romaji));
    if (_seen.length == widget.kana.length) widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    return ActivityCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: Text(widget.title, style: AppText.eyebrow())),
              Text(
                '${_seen.length}/${widget.kana.length}',
                style: AppText.body(12, weight: FontWeight.w800),
              ),
            ],
          ),
          Row(
            spacing: 6,
            children: [
              for (final kana in widget.kana)
                Expanded(child: _tile(context, kana)),
            ],
          ),
          Text(
            widget.caption,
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

  Widget _tile(BuildContext context, Kana kana) {
    final seen = _seen.contains(kana.romaji);
    return KanaTile(
      char: kana.char,
      color: seen ? AppColors.n5 : AppColors.white,
      height: 72,
      kanaSize: 30,
      semanticsLabel: seen
          ? kana.semanticsLabel
          : '${kana.char}, tocá para ver cómo suena',
      semanticsHint: 'Tocá para escuchar',
      onTap: () => _tap(kana),
      footer: seen
          ? Bump(
              duration: motionDuration(context, 400),
              child: Text(
                kana.romaji,
                style: AppText.body(14, weight: FontWeight.w800, height: 1.1),
              ),
            )
          : Text(
              '?',
              style: AppText.body(
                12,
                weight: FontWeight.w800,
                height: 1.1,
                color: AppColors.muted,
              ),
            ),
    );
  }
}
