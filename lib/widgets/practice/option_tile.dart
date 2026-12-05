import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/kana.dart';
import '../../practice/practice_settings.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_decorations.dart';
import '../../theme/app_text.dart';
import '../lesson/motion.dart';

/// Where an option is in the life of a question.
enum OptionState {
  idle,

  /// Picked, not confirmed yet.
  selected,

  /// After confirming: the right answer.
  correct,

  /// After confirming: the wrong option the learner picked.
  wrong,
}

/// One of the four answers. Behaves as a radio button of its group.
class PracticeOptionTile extends StatelessWidget {
  const PracticeOptionTile({
    super.key,
    required this.kind,
    required this.kana,
    required this.number,
    required this.state,
    required this.confirmed,
    required this.playing,
    required this.onTap,
  });

  final PracticeOptionKind kind;
  final Kana kana;

  /// Position from 1, for "Opción N" tiles.
  final int number;
  final OptionState state;

  /// Whether the question was confirmed (audio tiles then reveal their romaji).
  final bool confirmed;

  /// Whether this tile's sound is sounding (accent ring).
  final bool playing;
  final VoidCallback onTap;

  bool get _pressed => state != OptionState.idle;

  Color get _fill => switch (state) {
    OptionState.idle => AppColors.white,
    OptionState.selected => AppColors.n5,
    OptionState.correct => AppColors.practice,
    OptionState.wrong => AppColors.kana,
  };

  /// What a screen reader says. A kana option is read as the bare kana: adding
  /// its romaji would give away the answer of a listening question.
  String get semanticsLabel {
    final base = switch (kind) {
      PracticeOptionKind.romaji => kana.romaji,
      PracticeOptionKind.kana => kana.char,
      PracticeOptionKind.audio =>
        'Opción $number${confirmed ? ', ${kana.romaji}' : ', tocá para escuchar'}',
    };
    return switch (state) {
      OptionState.idle => base,
      OptionState.selected => '$base, seleccionada',
      OptionState.correct => '$base, correcta',
      OptionState.wrong => '$base, tu respuesta, incorrecta',
    };
  }

  @override
  Widget build(BuildContext context) {
    final tile = AnimatedContainer(
      duration: motionDuration(context, 150),
      // Pressed look: down by the depth of the shadow it loses.
      transform: Matrix4.translationValues(0, _pressed ? 4 : 0, 0),
      constraints: const BoxConstraints(minHeight: 88),
      decoration: AppDecorations.card(
        color: _fill,
        radius: AppRadii.optionTile,
        shadows: [
          if (!_pressed) ...AppDecorations.hardShadowSmall,
          if (playing) ...AppDecorations.ringWide,
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                child: _content(),
              ),
              if (state == OptionState.correct)
                const _Badge(icon: Icons.check_rounded, size: 13),
              if (state == OptionState.wrong)
                const _Badge(icon: Icons.close_rounded, size: 12),
            ],
          ),
        ),
      ),
    );
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: state != OptionState.idle,
      label: semanticsLabel,
      excludeSemantics: true,
      onTap: onTap,
      child: switch (state) {
        OptionState.correct => _Reaction(shake: false, child: tile),
        OptionState.wrong => _Reaction(shake: true, child: tile),
        _ => tile,
      },
    );
  }

  Widget _content() => switch (kind) {
    PracticeOptionKind.romaji => Text(
      kana.romaji,
      textAlign: TextAlign.center,
      style: AppText.body(28, weight: FontWeight.w800, height: 1),
    ),
    PracticeOptionKind.kana => Text(
      kana.char,
      textAlign: TextAlign.center,
      // Fixed-size glyph: the tile's height does not follow the text scale.
      textScaler: TextScaler.noScaling,
      style: AppText.kana(42),
    ),
    PracticeOptionKind.audio => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 10,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
            border: AppDecorations.inkBorder,
          ),
          child: const Icon(
            Icons.volume_up_outlined,
            size: 20,
            color: AppColors.ink,
          ),
        ),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Opción $number',
                style: AppText.body(16, weight: FontWeight.w800, height: 1.15),
              ),
              if (confirmed)
                Text(
                  kana.romaji,
                  style: AppText.body(
                    14,
                    weight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  };
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.size});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 8,
      top: 8,
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
          border: AppDecorations.inkBorder,
        ),
        child: Icon(icon, size: size, color: AppColors.ink),
      ),
    );
  }
}

/// A one-shot shake (wrong) or bump (right) when the tile shows its result.
class _Reaction extends StatelessWidget {
  const _Reaction({required this.shake, required this.child});

  final bool shake;
  final Widget child;

  static const _shakeX = [0.0, -6.0, 6.0, -4.0, 4.0, 0.0];

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: motionDuration(context, shake ? 450 : 400),
      builder: (context, t, child) {
        if (shake) {
          final at = t * (_shakeX.length - 1);
          final i = at.floor().clamp(0, _shakeX.length - 2);
          final dx = _shakeX[i] + (_shakeX[i + 1] - _shakeX[i]) * (at - i);
          return Transform.translate(offset: Offset(dx, 0), child: child);
        }
        return Transform.scale(
          scale: 1 + 0.06 * math.sin(math.pi * t),
          child: child,
        );
      },
      child: child,
    );
  }
}
