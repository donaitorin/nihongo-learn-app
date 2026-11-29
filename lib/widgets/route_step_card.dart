import 'package:flutter/material.dart';

import '../models/route_step.dart';
import '../theme/app_colors.dart';
import '../theme/app_decorations.dart';
import '../theme/app_text.dart';
import 'ink_button_label.dart';
import 'ink_card.dart';

/// Card of one step of a learning route. The look depends on the step type.
class RouteStepCard extends StatelessWidget {
  const RouteStepCard({super.key, required this.step, required this.onTap});

  final RouteStep step;
  final VoidCallback onTap;

  bool get _isLesson => step.type == StepType.lesson;

  @override
  Widget build(BuildContext context) {
    final meta = step.meta;
    return InkCard(
      color: _isLesson ? AppColors.lesson : AppColors.practice,
      radius: AppRadii.routeCard,
      shadow: true,
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      semanticsLabel:
          '${_isLesson ? 'Lección' : 'Práctica'}. ${step.title}. ${step.subtitle}',
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          Positioned(
            right: _isLesson ? -22 : -8,
            top: _isLesson ? -30 : null,
            bottom: _isLesson ? null : -34,
            child: ExcludeSemantics(
              child: IgnorePointer(
                child: Text(
                  step.glyph,
                  style: AppText.decoration(
                    _isLesson ? 100 : 80,
                    color: AppColors.white.withValues(alpha: 0.45),
                  ),
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                runSpacing: 4,
                children: [
                  _Badge(isLesson: _isLesson),
                  if (meta != null)
                    Text(
                      meta,
                      style: AppText.body(11, weight: FontWeight.w800),
                    ),
                ],
              ),
              Text(step.title, style: AppText.display(22, height: 1.1)),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 230),
                child: Text(
                  step.subtitle,
                  style: AppText.body(13, height: 1.35),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: InkButtonLabel(
                  label: step.cta,
                  height: 44,
                  fontSize: 14,
                  iconSize: 16,
                  horizontalPadding: 16,
                  light: !_isLesson,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.isLesson});

  final bool isLesson;

  @override
  Widget build(BuildContext context) {
    final foreground = isLesson ? AppColors.white : AppColors.ink;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: isLesson ? 3 : 2),
      decoration: BoxDecoration(
        color: isLesson ? AppColors.ink : AppColors.white,
        border: isLesson ? null : AppDecorations.inkBorder,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Icon(
            isLesson ? Icons.menu_book_rounded : Icons.grid_view_rounded,
            size: 12,
            color: foreground,
          ),
          Text(
            isLesson ? 'LECCIÓN' : 'PRÁCTICA',
            style: AppText.eyebrow(color: foreground),
          ),
        ],
      ),
    );
  }
}
