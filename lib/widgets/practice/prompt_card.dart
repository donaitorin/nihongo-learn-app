import 'package:flutter/material.dart';

import '../../data/kana.dart';
import '../../practice/practice_settings.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_decorations.dart';
import '../../theme/app_text.dart';
import '../lesson/motion.dart';

/// The question: the kana to read, or the button to hear the sound again.
class PromptCard extends StatelessWidget {
  const PromptCard({
    super.key,
    required this.mode,
    required this.kana,
    required this.questionIndex,
    required this.playing,
    required this.onPlay,
  });

  final PracticeMode mode;
  final Kana kana;

  /// Changes with every question so the kana pops in again.
  final int questionIndex;

  /// Whether the prompt sound is sounding (pulses the listening button).
  final bool playing;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final reading = mode == PracticeMode.reading;
    return Container(
      constraints: const BoxConstraints(minHeight: 250),
      decoration: AppDecorations.card(
        color: AppColors.white,
        radius: AppRadii.practiceCard,
        shadows: AppDecorations.hardShadowLarge,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 34, 16, 16),
            child: reading
                ? _PopIn(
                    key: ValueKey(questionIndex),
                    child: ExcludeSemantics(
                      // The kana is the question: it is read out as the
                      // prompt label below, never split from the options.
                      child: Text(
                        kana.char,
                        style: AppText.kana(150),
                        textScaler: TextScaler.noScaling,
                      ),
                    ),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 10,
                    children: [
                      PlayPromptButton(playing: playing, onTap: onPlay),
                      Text(
                        'Tocá para escuchar otra vez',
                        textAlign: TextAlign.center,
                        style: AppText.body(
                          13,
                          weight: FontWeight.w800,
                          color: AppColors.accent,
                        ),
                      ),
                    ],
                  ),
          ),
          Positioned(
            left: 16,
            top: 14,
            child: Text(
              reading ? '¿CÓMO SE LEE?' : '¿QUÉ ESCUCHASTE?',
              style: AppText.eyebrow(),
            ),
          ),
          if (reading)
            // Screen readers get the kana as the question itself.
            Positioned.fill(
              child: Semantics(
                label: '¿Cómo se lee? ${kana.char}',
                excludeSemantics: true,
                child: const SizedBox.expand(),
              ),
            ),
        ],
      ),
    );
  }
}

/// Scale .85 → 1 with a small overshoot, as the mockup's `pq-in`.
class _PopIn extends StatelessWidget {
  const _PopIn({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: motionDuration(context, 350),
      curve: Curves.easeOutBack,
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0, 1),
        child: Transform.scale(scale: 0.85 + 0.15 * t, child: child),
      ),
      child: child,
    );
  }
}

/// Big round play button. While [playing] it pulses a ring (a still ring with
/// reduced motion).
class PlayPromptButton extends StatefulWidget {
  const PlayPromptButton({
    super.key,
    required this.playing,
    required this.onTap,
  });

  final bool playing;
  final VoidCallback onTap;

  @override
  State<PlayPromptButton> createState() => _PlayPromptButtonState();
}

class _PlayPromptButtonState extends State<PlayPromptButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(PlayPromptButton old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final animate = widget.playing && !reducedMotionOf(context);
    if (animate && !_pulse.isAnimating) {
      _pulse.repeat();
    } else if (!animate && _pulse.isAnimating) {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = widget.playing && reducedMotionOf(context);
    return Semantics(
      button: true,
      label: 'Escuchar el sonido otra vez',
      excludeSemantics: true,
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, child) => DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              ...AppDecorations.hardShadowLarge,
              if (still) ...AppDecorations.ringWide,
              if (_pulse.isAnimating)
                BoxShadow(
                  color: AppColors.kana.withValues(
                    alpha: 0.65 * (1 - _pulse.value),
                  ),
                  spreadRadius: 24 * _pulse.value,
                ),
            ],
          ),
          child: child,
        ),
        child: Material(
          color: AppColors.kana,
          shape: const CircleBorder(
            side: BorderSide(
              color: AppColors.ink,
              width: AppDecorations.borderWidth,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            child: const SizedBox.square(
              dimension: 124,
              child: Icon(
                Icons.volume_up_outlined,
                size: 54,
                color: AppColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
