import 'package:flutter/material.dart';

import '../../data/kana.dart';
import '../../practice/practice_feedback_text.dart';
import '../../practice/practice_round.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_decorations.dart';
import '../../theme/app_text.dart';
import '../dashed_border.dart';
import '../lesson/motion.dart';
import 'practice_header.dart';

/// End of a round: score, the kana to review and what to do next.
class ResultView extends StatelessWidget {
  const ResultView({
    super.key,
    required this.round,
    required this.playingMissed,
    required this.bottomPadding,
    required this.onClose,
    required this.onPlayMissed,
    required this.onRetry,
    required this.onAgain,
  });

  final PracticeRound round;

  /// Index in [PracticeRound.missed] of the tile that is sounding, or null.
  final int? playingMissed;
  final double bottomPadding;
  final VoidCallback onClose;
  final ValueChanged<int> onPlayMissed;
  final VoidCallback onRetry;
  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) {
    final missed = round.missed;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(18, 18, 18, bottomPadding),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: constraints.maxHeight - 18 - bottomPadding,
          ),
          // Intrinsic height so the spacer pushes the buttons to the bottom
          // when the content is short, and lets the page scroll when it is not.
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                PracticeHeader(
                  syllabary: round.syllabary,
                  mode: round.mode,
                  onClose: onClose,
                ),
                _ScoreCard(round: round),
                if (missed.isEmpty)
                  const _NoMistakes()
                else
                  _Missed(
                    missed: missed,
                    playing: playingMissed,
                    onPlay: onPlayMissed,
                  ),
                const Spacer(),
                ..._actions(context, missed.length),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _actions(BuildContext context, int missedCount) => [
    if (missedCount > 0)
      _ResultButton(
        label: 'Repasar errores ($missedCount)',
        dark: true,
        onTap: onRetry,
      ),
    _ResultButton(label: 'Otra ronda', dark: false, onTap: onAgain),
    Semantics(
      button: true,
      label: 'Volver a Kana',
      excludeSemantics: true,
      onTap: onClose,
      child: InkWell(
        onTap: onClose,
        child: Container(
          height: 44,
          alignment: Alignment.center,
          child: Text(
            'Volver a Kana',
            style: AppText.body(
              14,
              weight: FontWeight.w800,
              color: AppColors.accent,
            ),
          ),
        ),
      ),
    ),
  ];
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.round});

  final PracticeRound round;

  @override
  Widget build(BuildContext context) {
    final score = '${round.correctCount}/${round.total}';
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: motionDuration(context, 350),
      curve: Curves.easeOutBack,
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0, 1),
        child: Transform.scale(scale: 0.85 + 0.15 * t, child: child),
      ),
      child: Semantics(
        container: true,
        label:
            'Ronda terminada. $score. '
            '${roundVerdict(round.correctCount, round.total)}',
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: AppDecorations.card(
            color: AppColors.n5,
            radius: AppRadii.practiceCard,
            shadows: AppDecorations.hardShadowLarge,
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              Positioned(
                right: -30,
                top: -46,
                child: Text(
                  '済',
                  style: AppText.decoration(
                    130,
                    color: AppColors.white.withValues(alpha: 0.45),
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  Text(
                    'RONDA TERMINADA',
                    style: AppText.eyebrow(color: AppColors.ink),
                  ),
                  // The score is a block of display text: it shrinks to fit
                  // instead of following the text scale past the card.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      score,
                      style: AppText.display(72, height: 1.05),
                    ),
                  ),
                  Text(
                    roundVerdict(round.correctCount, round.total),
                    style: AppText.body(18, weight: FontWeight.w800),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoMistakes extends StatelessWidget {
  const _NoMistakes();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: AppDecorations.card(
        color: AppColors.white,
        radius: AppRadii.practiceTile,
      ),
      child: Text(
        'No te equivocaste en ninguna. ¡Probá subir la dificultad en los ajustes!',
        style: AppText.body(14, height: 1.4),
      ),
    );
  }
}

class _Missed extends StatelessWidget {
  const _Missed({
    required this.missed,
    required this.playing,
    required this.onPlay,
  });

  final List<Kana> missed;
  final int? playing;
  final ValueChanged<int> onPlay;

  static const _columns = 4;
  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) {
    final rows = [
      for (var i = 0; i < missed.length; i += _columns)
        missed.sublist(i, (i + _columns).clamp(0, missed.length)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Row(
          spacing: 8,
          children: [
            Semantics(
              header: true,
              child: Text(
                'PARA REPASAR',
                style: AppText.body(
                  13,
                  weight: FontWeight.w800,
                  letterSpacing: 0.78,
                ),
              ),
            ),
            const Expanded(child: DashedLine(color: AppColors.dividerDash)),
          ],
        ),
        Column(
          spacing: _gap,
          children: [
            for (final (r, row) in rows.indexed)
              Row(
                spacing: _gap,
                children: [
                  for (var c = 0; c < _columns; c++)
                    Expanded(
                      child: c < row.length
                          ? _MissedTile(
                              kana: row[c],
                              ring: playing == r * _columns + c,
                              onTap: () => onPlay(r * _columns + c),
                            )
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
          ],
        ),
        Text(
          'Tocá cada uno para escucharlo',
          style: AppText.body(12, color: AppColors.muted),
        ),
      ],
    );
  }
}

class _MissedTile extends StatelessWidget {
  const _MissedTile({
    required this.kana,
    required this.ring,
    required this.onTap,
  });

  final Kana kana;
  final bool ring;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${kana.char}, ${kana.romaji}, tocá para escuchar',
      excludeSemantics: true,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 72),
        decoration: AppDecorations.card(
          color: AppColors.kana,
          radius: AppRadii.practiceTile,
          shadows: ring ? AppDecorations.ringWide : null,
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 2,
                children: [
                  Text(
                    kana.char,
                    style: AppText.kana(30),
                    textScaler: TextScaler.noScaling,
                  ),
                  Text(
                    kana.romaji,
                    style: AppText.body(12, weight: FontWeight.w800),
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

class _ResultButton extends StatelessWidget {
  const _ResultButton({
    required this.label,
    required this.dark,
    required this.onTap,
  });

  final String label;
  final bool dark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Container(
        height: 54,
        decoration: BoxDecoration(
          color: dark ? AppColors.ink : AppColors.white,
          border: AppDecorations.inkBorder,
          borderRadius: BorderRadius.circular(AppRadii.bigButton),
          boxShadow: dark ? null : AppDecorations.hardShadowSmall,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadii.bigButton),
            onTap: onTap,
            child: Center(
              child: Text(
                label,
                style: AppText.body(
                  16,
                  weight: FontWeight.w800,
                  color: dark ? AppColors.white : AppColors.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
