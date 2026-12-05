import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_decorations.dart';
import '../../theme/app_text.dart';
import '../../widgets/lesson/pop_in.dart';
import 'activity_scope.dart';

/// End card: takeaways, the next step of the route, and exit buttons.
/// It has no gate.
class SummaryActivity extends StatelessWidget {
  const SummaryActivity({
    super.key,
    required this.glyph,
    required this.eyebrow,
    required this.title,
    required this.takeaways,
    this.next,
    required this.continueLabel,
    required this.restartLabel,
    required this.onContinue,
    required this.onRestart,
  });

  factory SummaryActivity.fromData(
    Map<String, Object?> data,
    ActivityScope scope,
  ) {
    final next = scope.nextStep;
    final target = next.target;
    return SummaryActivity(
      glyph: data.string('glyph'),
      eyebrow: data.string('eyebrow'),
      title: data.string('title'),
      takeaways: data.strings('takeaways'),
      next: next.line,
      continueLabel: next.label,
      restartLabel: data.string('restartLabel'),
      onContinue: () => target == null
          ? scope.onBackToRoute?.call()
          : scope.onOpenTarget(target),
      onRestart: scope.onRestart,
    );
  }

  final String glyph;
  final String eyebrow;
  final String title;
  final List<String> takeaways;

  /// Null when the lesson is the last step of its route.
  final String? next;
  final String continueLabel;
  final String restartLabel;
  final VoidCallback onContinue;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    return PopIn(
      child: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Container(
          decoration: AppDecorations.card(
            color: AppColors.practice,
            radius: AppRadii.summaryCard,
            shadow: true,
          ),
          foregroundDecoration: AppDecorations.borderOverlay(
            AppRadii.summaryCard,
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Positioned(
                right: -8,
                top: -22,
                child: ExcludeSemantics(
                  child: IgnorePointer(
                    child: Text(
                      glyph,
                      style: AppText.decoration(
                        116,
                        color: AppColors.white.withValues(alpha: 0.4),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 10,
                  children: [
                    Text(eyebrow, style: AppText.eyebrow(color: AppColors.ink)),
                    Text(title, style: AppText.display(22)),
                    for (final t in takeaways)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: AppDecorations.card(
                          color: AppColors.white,
                          radius: 12,
                        ),
                        child: Text(t, style: AppText.body(13, height: 1.35)),
                      ),
                    if (next != null)
                      Text(
                        next!,
                        style: AppText.body(12, weight: FontWeight.w800),
                      ),
                    Row(
                      spacing: 8,
                      children: [
                        Expanded(
                          child: _Button(
                            label: continueLabel,
                            dark: true,
                            onTap: onContinue,
                          ),
                        ),
                        _Button(label: restartLabel, onTap: onRestart),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Button extends StatelessWidget {
  const _Button({required this.label, required this.onTap, this.dark = false});

  final String label;
  final VoidCallback onTap;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final foreground = dark ? AppColors.white : AppColors.ink;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        decoration: BoxDecoration(
          color: dark ? AppColors.ink : AppColors.white,
          border: dark ? null : AppDecorations.inkBorder,
          borderRadius: BorderRadius.circular(AppRadii.box),
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            // Centered: the minimum height would otherwise sit below the label.
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 6,
                  children: [
                    Flexible(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: AppText.body(
                          14,
                          weight: FontWeight.w800,
                          color: foreground,
                        ),
                      ),
                    ),
                    if (dark)
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 16,
                        color: foreground,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
