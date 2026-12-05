import 'package:flutter/material.dart';

import '../../practice/practice_feedback_text.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_decorations.dart';
import '../../theme/app_text.dart';
import '../dashed_border.dart';
import '../lesson/motion.dart';
import 'circle_icon_button.dart';

/// The panel that slides up after confirming: result, the answer, a replay
/// button and "Siguiente".
class FeedbackPanel extends StatelessWidget {
  const FeedbackPanel({
    super.key,
    required this.text,
    required this.nextLabel,
    required this.onNext,
    required this.onReplay,
    required this.replaying,
    required this.bottomPadding,
  });

  final AnswerFeedbackText text;
  final String nextLabel;
  final VoidCallback onNext;
  final VoidCallback onReplay;
  final bool replaying;

  /// Clears the system navigation bar.
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: motionDuration(context, 300),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) =>
          FractionalTranslation(translation: Offset(0, 1 - t), child: child),
      child: Container(
        padding: EdgeInsets.fromLTRB(18, 16, 18, bottomPadding),
        decoration: BoxDecoration(
          color: text.correct ? AppColors.practice : AppColors.kana,
          border: const Border(
            top: BorderSide(
              color: AppColors.ink,
              width: AppDecorations.borderWidth,
            ),
          ),
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadii.practiceFeedback),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Row(
              spacing: 12,
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                      border: AppDecorations.inkBorder,
                    ),
                    child: Icon(
                      text.correct ? Icons.check_rounded : Icons.close_rounded,
                      size: text.correct ? 22 : 20,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                Expanded(
                  // One live region, so the result is announced when it shows.
                  child: MergeSemantics(
                    child: Semantics(
                      liveRegion: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: [
                          Text(
                            text.title,
                            style: AppText.display(20, height: 1.1),
                          ),
                          Text(
                            text.line,
                            style: AppText.body(
                              14,
                              weight: FontWeight.w800,
                              height: 1.35,
                            ),
                          ),
                          if (text.sub != null)
                            Text(
                              text.sub!,
                              style: AppText.body(13, height: 1.35),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                CircleIconButton(
                  icon: Icons.volume_up_outlined,
                  semanticsLabel: 'Escuchar la respuesta correcta',
                  ring: replaying,
                  onTap: onReplay,
                ),
              ],
            ),
            Semantics(
              button: true,
              label: nextLabel,
              excludeSemantics: true,
              onTap: onNext,
              child: Material(
                color: AppColors.ink,
                borderRadius: BorderRadius.circular(AppRadii.bigButton),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onNext,
                  child: Container(
                    height: 54,
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 8,
                      children: [
                        Text(
                          nextLabel,
                          style: AppText.body(
                            17,
                            weight: FontWeight.w800,
                            color: AppColors.white,
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 18,
                          color: AppColors.white,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Confirmar" button: dashed and disabled until an option is picked.
class ConfirmButton extends StatelessWidget {
  const ConfirmButton({super.key, required this.enabled, required this.onTap});

  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = enabled ? 'Confirmar' : 'Elegí una opción';
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      onTap: enabled ? onTap : null,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: enabled ? AppColors.ink : AppColors.white,
          borderRadius: BorderRadius.circular(AppRadii.bigButton),
          border: enabled ? AppDecorations.inkBorder : null,
          boxShadow: enabled ? AppDecorations.accentShadowSmall : null,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (!enabled)
              const DashedBorderBox(
                color: AppColors.ink,
                radius: AppRadii.bigButton,
              ),
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadii.bigButton),
                onTap: enabled ? onTap : null,
                child: Center(
                  child: Text(
                    label,
                    style: AppText.body(
                      17,
                      weight: FontWeight.w800,
                      color: enabled ? AppColors.white : AppColors.muted,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
