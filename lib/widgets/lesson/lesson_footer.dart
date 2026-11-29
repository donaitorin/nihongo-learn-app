import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_decorations.dart';
import '../../theme/app_text.dart';
import 'pop_in.dart';

enum FooterState { typing, hint, chip }

/// Bottom bar of a lesson. Shows one of three things, in this order of
/// priority: the guide typing, the hint for the pending activity, or the
/// reply chip.
class LessonFooter extends StatelessWidget {
  const LessonFooter({
    super.key,
    required this.state,
    required this.typingLabel,
    this.hint,
    this.chip,
    this.onChipTap,
  });

  final FooterState? state;
  final String typingLabel;
  final String? hint;
  final String? chip;
  final VoidCallback? onChipTap;

  /// Designed bottom padding; the system inset only ever makes it larger.
  static const _baseBottomPadding = 22.0;

  @override
  Widget build(BuildContext context) {
    // The lesson screen lets this bar reach the screen edge (the white fill
    // runs under the system bar), so it must clear the system navigation bar
    // itself: with Android's 3-button navigation the chip was half hidden.
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Container(
      constraints: const BoxConstraints(minHeight: 84),
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        18,
        12,
        18,
        math.max(_baseBottomPadding, bottomInset),
      ),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(
          top: BorderSide(
            color: AppColors.ink,
            width: AppDecorations.borderWidth,
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 6,
        children: [
          if (state == FooterState.chip) ...[
            Text('TOCÁ PARA RESPONDER', style: AppText.eyebrow()),
            PopIn(
              alignment: Alignment.bottomRight,
              child: _ReplyChip(label: chip!, onTap: onChipTap),
            ),
          ],
          if (state == FooterState.hint)
            Align(
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  const Icon(
                    Icons.arrow_upward_rounded,
                    size: 16,
                    color: AppColors.accent,
                  ),
                  Flexible(
                    child: Text(
                      hint!,
                      style: AppText.body(
                        13,
                        weight: FontWeight.w800,
                        color: AppColors.accent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (state == FooterState.typing)
            Align(
              alignment: Alignment.center,
              child: Text(
                typingLabel,
                style: AppText.body(
                  12,
                  weight: FontWeight.w700,
                  color: AppColors.muted,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ReplyChip extends StatelessWidget {
  const _ReplyChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppDecorations.card(
        color: AppColors.n5,
        radius: AppRadii.chip,
        shadows: AppDecorations.hardShadowTiny,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            // Centered: a ConstrainedBox pins its child to the top, which left
            // the extra height of the minimum all below the text.
            child: Center(
              widthFactor: 1,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Text(
                  label,
                  textAlign: TextAlign.right,
                  style: AppText.body(14, weight: FontWeight.w800),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
