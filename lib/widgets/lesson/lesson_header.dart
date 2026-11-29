import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_decorations.dart';
import '../../theme/app_text.dart';
import 'guide_avatar.dart';
import 'motion.dart';

/// Top bar of a lesson: close button, guide, title and progress segments.
class LessonHeader extends StatelessWidget {
  const LessonHeader({
    super.key,
    required this.guideName,
    required this.guideGlyph,
    required this.subtitle,
    required this.segmentCount,
    required this.currentSegment,
    required this.isSegmentDone,
    this.onClose,
  });

  final String guideName;
  final String guideGlyph;
  final String subtitle;
  final int segmentCount;

  /// 0-based index of the segment in progress.
  final int currentSegment;
  final bool Function(int index) isSegmentDone;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppColors.ink,
            width: AppDecorations.borderWidth,
          ),
        ),
      ),
      child: Column(
        spacing: 12,
        children: [
          Row(
            spacing: 12,
            children: [
              _CloseButton(onClose: onClose),
              GuideAvatar(glyph: guideGlyph, size: 44),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      guideName,
                      style: AppText.body(15, weight: FontWeight.w800),
                    ),
                    Text(
                      subtitle,
                      style: AppText.body(12, color: AppColors.accent),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Semantics(
            label: 'Progreso: parte ${currentSegment + 1} de $segmentCount',
            child: ExcludeSemantics(
              child: Row(
                spacing: 5,
                children: [
                  for (var i = 0; i < segmentCount; i++)
                    Expanded(
                      child: AnimatedContainer(
                        duration: motionDuration(context, 400),
                        height: 8,
                        decoration: BoxDecoration(
                          color: isSegmentDone(i)
                              ? AppColors.kana
                              : (i == currentSegment
                                    ? AppColors.n5
                                    : AppColors.white),
                          border: AppDecorations.inkBorder,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onClose});

  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Salir de la lección',
      excludeSemantics: true,
      child: Material(
        color: AppColors.white,
        shape: const CircleBorder(
          side: BorderSide(
            color: AppColors.ink,
            width: AppDecorations.borderWidth,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onClose ?? () => Navigator.of(context).maybePop(),
          child: const SizedBox.square(
            dimension: 44,
            child: Icon(Icons.close_rounded, size: 18, color: AppColors.ink),
          ),
        ),
      ),
    );
  }
}
