import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_decorations.dart';
import '../../theme/app_text.dart';

/// One choice of a [SegmentedControl].
class Segment<T> {
  const Segment({
    required this.value,
    required this.label,
    required this.color,
    this.semanticsLabel,
    this.semanticsHint,
  });

  final T value;
  final String label;

  /// Fill while selected.
  final Color color;
  final String? semanticsLabel;

  /// Announced after the label, for segments that play a sound.
  final String? semanticsHint;
}

/// Bordered row of mutually exclusive choices. [onSelect] fires on every tap,
/// including the selected segment, so callers can replay a sound.
class SegmentedControl<T> extends StatelessWidget {
  const SegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onSelect,
    required this.semanticsLabel,
    this.fontSize = 14,
  });

  final List<Segment<T>> segments;
  final T selected;
  final ValueChanged<T> onSelect;
  final String semanticsLabel;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: semanticsLabel,
      child: Container(
        // The border is painted again on top so the selected fill cannot cover
        // its rounded corners.
        foregroundDecoration: AppDecorations.borderOverlay(AppRadii.box),
        decoration: BoxDecoration(
          border: AppDecorations.inkBorder,
          borderRadius: BorderRadius.circular(AppRadii.box),
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, s) in segments.indexed) ...[
                if (i > 0)
                  const SizedBox(
                    width: AppDecorations.borderWidth,
                    child: ColoredBox(color: AppColors.ink),
                  ),
                Expanded(
                  child: _SegmentButton(
                    segment: s,
                    selected: s.value == selected,
                    fontSize: fontSize,
                    onTap: () => onSelect(s.value),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SegmentButton<T> extends StatelessWidget {
  const _SegmentButton({
    required this.segment,
    required this.selected,
    required this.fontSize,
    required this.onTap,
  });

  final Segment<T> segment;
  final bool selected;
  final double fontSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: segment.semanticsLabel ?? segment.label,
      hint: segment.semanticsHint,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected ? segment.color : AppColors.white,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Text(
              segment.label,
              textAlign: TextAlign.center,
              style: AppText.body(fontSize, weight: FontWeight.w800),
            ),
          ),
        ),
      ),
    );
  }
}
