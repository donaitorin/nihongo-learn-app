import 'package:flutter/material.dart';

import '../data/kana.dart';
import '../models/syllabary.dart';
import '../services/table_marks.dart';
import '../theme/app_colors.dart';
import '../theme/app_decorations.dart';
import '../theme/app_text.dart';
import '../theme/kana_mark_style.dart';
import 'lesson/motion.dart';

/// "MOSTRAR TAMBIÉN": one toggle per mark and the table's hint. Both toggles
/// can be on at once.
class MarkToggleCard extends StatelessWidget {
  const MarkToggleCard({
    super.key,
    required this.syllabary,
    required this.marks,
  });

  final Syllabary syllabary;
  final TableMarks marks;

  static const _toggles = [KanaMark.tenten, KanaMark.maru];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: AppDecorations.card(
        color: AppColors.white,
        radius: AppRadii.box,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Text('MOSTRAR TAMBIÉN', style: AppText.eyebrow()),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                for (final mark in _toggles)
                  Expanded(
                    child: MarkToggleButton(
                      mark: mark,
                      sample: kanaMarkSample(syllabary, mark),
                      on: marks.isOn(mark),
                      onTap: () => marks.toggle(mark),
                    ),
                  ),
              ],
            ),
          ),
          Row(
            spacing: 8,
            children: [
              const ExcludeSemantics(
                child: Icon(
                  Icons.volume_up_outlined,
                  size: 16,
                  color: AppColors.muted,
                ),
              ),
              Expanded(
                child: Text(
                  'Tocá un carácter para escuchar cómo suena',
                  style: AppText.body(12, color: AppColors.muted),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One mark toggle: off is white with a hard shadow and a plus, on is the
/// mark color, pressed down, with a check. Shared by the practice tables and
/// the practice settings sheet.
class MarkToggleButton extends StatelessWidget {
  const MarkToggleButton({
    super.key,
    required this.mark,
    required this.on,
    required this.onTap,
    this.sample,
    this.onLabel = 'activado',
    this.offLabel = 'desactivado',
  });

  final KanaMark mark;
  final bool on;
  final VoidCallback onTap;

  /// A few kana the mark makes, under the title; none hides the line.
  final String? sample;

  /// Spoken state: "Tenten, activado" by default.
  final String onLabel;
  final String offLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      toggled: on,
      label: '${mark.title}, ${on ? onLabel : offLabel}',
      excludeSemantics: true,
      onTap: onTap,
      child: AnimatedContainer(
        duration: motionDuration(context, 120),
        // Pressed look: down by the depth of the shadow it loses.
        transform: Matrix4.translationValues(0, on ? 3 : 0, 0),
        constraints: const BoxConstraints(minHeight: 52),
        decoration: AppDecorations.card(
          color: on ? mark.color : AppColors.white,
          radius: AppRadii.box,
          shadows: on ? null : AppDecorations.hardShadowTiny,
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                spacing: 8,
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                      border: AppDecorations.inkBorder,
                    ),
                    child: MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1,
                      child: Text(
                        mark.glyph,
                        style: AppText.kana(22).copyWith(height: 1),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          mark.title,
                          style: AppText.body(14, weight: FontWeight.w800),
                        ),
                        if (sample != null)
                          Text(sample!, style: AppText.kana(13)),
                      ],
                    ),
                  ),
                  Icon(
                    on ? Icons.check_rounded : Icons.add_rounded,
                    size: 18,
                    color: AppColors.ink,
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
