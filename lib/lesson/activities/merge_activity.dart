import 'package:flutter/material.dart';

import '../../data/kana.dart';
import '../../models/syllabary.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_decorations.dart';
import '../../theme/app_text.dart';
import '../../widgets/dashed_border.dart';
import '../../widgets/lesson/activity_card.dart';
import '../../widgets/lesson/motion.dart';
import '../../widgets/lesson/pop_in.dart';
import 'activity_scope.dart';

/// Two Latin letters slide together into one kana. Gate: the user tapped.
class MergeActivity extends StatefulWidget {
  const MergeActivity({
    super.key,
    required this.left,
    required this.right,
    required this.result,
    required this.doneCaption,
    required this.onComplete,
  });

  factory MergeActivity.fromData(
    Map<String, Object?> data,
    ActivityScope scope,
  ) {
    final romaji = data.string('result');
    final kana = kanaFor(Syllabary.hiragana, romaji);
    if (kana == null) throw FormatException('Unknown kana "$romaji"');
    return MergeActivity(
      left: data.string('left'),
      right: data.string('right'),
      result: kana,
      doneCaption: data.string('doneCaption'),
      onComplete: scope.onComplete,
    );
  }

  final String left;
  final String right;
  final Kana result;
  final String doneCaption;
  final VoidCallback onComplete;

  @override
  State<MergeActivity> createState() => _MergeActivityState();
}

class _MergeActivityState extends State<MergeActivity> {
  bool _merged = false;

  void _merge() {
    if (_merged) return;
    setState(() => _merged = true);
    widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    return ActivityCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Expanded(child: _latinPanel()),
                Expanded(child: _japanesePanel(context)),
              ],
            ),
          ),
          if (!_merged)
            _MergeButton(
              label: 'Tocá para juntar ${widget.left} + ${widget.right}',
              onTap: _merge,
            )
          else
            PopIn(
              delay: const Duration(milliseconds: 700),
              child: Text(
                '${widget.left}${widget.right} = ${widget.result.char} · '
                '${widget.doneCaption}',
                textAlign: TextAlign.center,
                style: AppText.body(
                  12,
                  weight: FontWeight.w800,
                  color: AppColors.accent,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _latinPanel() => _Panel(
    title: 'ESPAÑOL',
    caption: '2 letras',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 5,
      children: [
        _LetterTile(widget.left, color: AppColors.white),
        _LetterTile(widget.right, color: AppColors.n5),
      ],
    ),
  );

  Widget _japanesePanel(BuildContext context) => _Panel(
    title: 'JAPONÉS',
    caption: _merged ? '1 carácter' : '¿Cuántos?',
    child: SizedBox(
      width: 86,
      height: 54,
      child: _merged
          ? _MergedStage(
              left: widget.left,
              right: widget.right,
              kana: widget.result,
              duration: motionDuration(context, 1100),
            )
          : const Stack(
              children: [
                Positioned(left: 0, top: 2, child: _EmptySlot()),
                Positioned(right: 0, top: 2, child: _EmptySlot()),
              ],
            ),
    ),
  );
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.title,
    required this.caption,
    required this.child,
  });

  final String title;
  final String caption;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadii.box),
      ),
      child: Column(
        spacing: 5,
        children: [
          Text(title, style: AppText.eyebrow()),
          SizedBox(height: 54, child: Center(child: child)),
          Text(caption, style: AppText.body(12)),
        ],
      ),
    );
  }
}

class _LetterTile extends StatelessWidget {
  const _LetterTile(this.letter, {required this.color});

  final String letter;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 50,
      alignment: Alignment.center,
      decoration: AppDecorations.card(color: color, radius: AppRadii.tile),
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1,
        child: Text(letter, style: AppText.body(22, weight: FontWeight.w800)),
      ),
    );
  }
}

class _EmptySlot extends StatelessWidget {
  const _EmptySlot();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 50,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DashedBorderBox(color: AppColors.ink, radius: AppRadii.tile),
          Center(
            child: Text(
              '?',
              style: AppText.body(
                22,
                weight: FontWeight.w800,
                color: AppColors.muted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The two letters slide toward each other and fade while the kana pops in.
class _MergedStage extends StatelessWidget {
  const _MergedStage({
    required this.left,
    required this.right,
    required this.kana,
    required this.duration,
  });

  final String left;
  final String right;
  final Kana kana;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      builder: (context, t, _) {
        // Letters move during the first 55%; the kana appears from 40%.
        final slide = Curves.easeIn.transform((t / 0.55).clamp(0, 1));
        final pop = ((t - 0.4) / 0.6).clamp(0.0, 1.0);
        final scale = pop < 0.5833
            ? 0.2 + (1.15 - 0.2) * (pop / 0.5833)
            : 1.15 - 0.15 * ((pop - 0.5833) / 0.4167);
        return Stack(
          children: [
            Positioned(
              left: 0 + 30 * slide,
              top: 2,
              child: Opacity(
                opacity: 1 - slide,
                child: _LetterTile(left, color: AppColors.white),
              ),
            ),
            Positioned(
              right: 0 + 30 * slide,
              top: 2,
              child: Opacity(
                opacity: 1 - slide,
                child: _LetterTile(right, color: AppColors.n5),
              ),
            ),
            Positioned(
              left: 15,
              top: 0,
              child: Opacity(
                opacity: pop.clamp(0.0, 1.0),
                child: Transform.scale(
                  scale: scale,
                  child: Container(
                    width: 56,
                    height: 54,
                    alignment: Alignment.center,
                    decoration: AppDecorations.card(
                      color: AppColors.hiragana,
                      radius: AppRadii.box,
                    ),
                    child: Semantics(
                      label: kana.semanticsLabel,
                      child: ExcludeSemantics(
                        child: MediaQuery.withClampedTextScaling(
                          maxScaleFactor: 1,
                          child: Text(kana.char, style: AppText.kana(34)),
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
    );
  }
}

class _MergeButton extends StatelessWidget {
  const _MergeButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.ink,
      borderRadius: BorderRadius.circular(AppRadii.box),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 46),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
    );
  }
}
