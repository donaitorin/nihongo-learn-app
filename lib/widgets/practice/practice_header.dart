import 'package:flutter/material.dart';

import '../../models/syllabary.dart';
import '../../practice/practice_settings.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_decorations.dart';
import '../../theme/app_text.dart';
import '../lesson/motion.dart';
import 'circle_icon_button.dart';

/// Close button, kicker, syllabary title and, while a round is on, the
/// settings button.
class PracticeHeader extends StatelessWidget {
  const PracticeHeader({
    super.key,
    required this.syllabary,
    required this.mode,
    required this.onClose,
    this.onSettings,
  });

  final Syllabary syllabary;
  final PracticeMode mode;
  final VoidCallback onClose;

  /// Null hides the settings button (the end-of-round screen has none).
  final VoidCallback? onSettings;

  static String kickerOf(PracticeMode mode) => switch (mode) {
    PracticeMode.reading => 'PRÁCTICA DE LECTURA',
    PracticeMode.listening => 'PRÁCTICA DE ESCUCHA',
  };

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12,
      children: [
        CircleIconButton(
          icon: Icons.close_rounded,
          iconSize: 18,
          semanticsLabel: 'Salir de la práctica',
          onTap: onClose,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                kickerOf(mode),
                style: AppText.eyebrow(color: AppColors.accent),
              ),
              Semantics(
                header: true,
                child: Text(
                  syllabary.title,
                  style: AppText.display(22, height: 1.1),
                ),
              ),
            ],
          ),
        ),
        if (onSettings != null)
          CircleIconButton(
            icon: Icons.tune_rounded,
            semanticsLabel: 'Ajustes de práctica',
            onTap: onSettings!,
          ),
      ],
    );
  }
}

/// Round progress: bar, "n / total" and the correct-answers chip.
class PracticeProgress extends StatelessWidget {
  const PracticeProgress({
    super.key,
    required this.answered,
    required this.position,
    required this.total,
    required this.correct,
  });

  /// Questions confirmed so far.
  final int answered;

  /// Question number shown ("3 / 10"), from 1.
  final int position;
  final int total;
  final int correct;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 10,
      children: [
        Expanded(
          child: Semantics(
            label: 'Progreso de la ronda',
            value: '$answered de $total',
            child: ExcludeSemantics(
              child: Container(
                height: 14,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  border: AppDecorations.inkBorder,
                  borderRadius: BorderRadius.circular(7),
                ),
                clipBehavior: Clip.antiAlias,
                alignment: Alignment.centerLeft,
                child: AnimatedFractionallySizedBox(
                  duration: motionDuration(context, 300),
                  curve: Curves.easeOut,
                  widthFactor: total == 0 ? 0 : answered / total,
                  heightFactor: 1,
                  child: const ColoredBox(color: AppColors.n5),
                ),
              ),
            ),
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 44),
          child: Text(
            '$position / $total',
            textAlign: TextAlign.right,
            style: AppText.body(13, weight: FontWeight.w800),
          ),
        ),
        Semantics(
          label: 'Correctas: $correct',
          excludeSemantics: true,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.practice,
              border: AppDecorations.inkBorder,
              borderRadius: BorderRadius.circular(AppRadii.pill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                const Icon(Icons.check_rounded, size: 12, color: AppColors.ink),
                Text(
                  '$correct',
                  style: AppText.body(12, weight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
