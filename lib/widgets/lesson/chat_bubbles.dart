import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_decorations.dart';
import '../../theme/app_text.dart';
import 'guide_avatar.dart';
import 'motion.dart';
import 'pop_in.dart';

/// Width reserved at the left of guide rows for the avatar plus its gap.
/// Activity cards use it as their left margin so they line up with bubbles.
const chatAvatarSize = 30.0;
const chatAvatarGap = 8.0;
const chatIndent = chatAvatarSize + chatAvatarGap;

const _guideBubbleShape = BorderRadius.only(
  topLeft: Radius.circular(AppRadii.bubble),
  topRight: Radius.circular(AppRadii.bubble),
  bottomRight: Radius.circular(AppRadii.bubble),
  bottomLeft: Radius.circular(AppRadii.bubbleTail),
);

const _userBubbleShape = BorderRadius.only(
  topLeft: Radius.circular(AppRadii.bubble),
  topRight: Radius.circular(AppRadii.bubble),
  bottomLeft: Radius.circular(AppRadii.bubble),
  bottomRight: Radius.circular(AppRadii.bubbleTail),
);

/// Text bubble of the guide, on the left. The avatar shows only on the first
/// bubble of a run; later ones keep an empty slot so bubbles stay aligned.
class GuideBubble extends StatelessWidget {
  const GuideBubble({
    super.key,
    required this.text,
    required this.avatarGlyph,
    required this.showAvatar,
  });

  final String text;
  final String avatarGlyph;
  final bool showAvatar;

  @override
  Widget build(BuildContext context) {
    return PopIn(
      child: _GuideRow(
        avatarGlyph: showAvatar ? avatarGlyph : null,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.white,
            border: AppDecorations.inkBorder,
            borderRadius: _guideBubbleShape,
          ),
          child: Text(text, style: AppText.body(14, height: 1.45)),
        ),
      ),
    );
  }
}

class _GuideRow extends StatelessWidget {
  const _GuideRow({required this.avatarGlyph, required this.child});

  /// Null leaves the avatar slot empty.
  final String? avatarGlyph;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Align(
        alignment: Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.9),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: chatAvatarGap,
            children: [
              if (avatarGlyph != null)
                GuideAvatar(glyph: avatarGlyph!, size: chatAvatarSize)
              else
                const SizedBox(width: chatAvatarSize),
              Flexible(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

/// The user's reply, on the right, in the accent color.
class UserBubble extends StatelessWidget {
  const UserBubble({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: LayoutBuilder(
        builder: (context, constraints) => ConstrainedBox(
          constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.8),
          child: PopIn(
            alignment: Alignment.bottomRight,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.accent,
                border: AppDecorations.inkBorder,
                borderRadius: _userBubbleShape,
              ),
              child: Text(
                text,
                style: AppText.body(14, height: 1.45, color: AppColors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Three bouncing dots in a guide bubble.
class TypingIndicator extends StatefulWidget {
  const TypingIndicator({
    super.key,
    required this.avatarGlyph,
    required this.semanticsLabel,
  });

  final String avatarGlyph;
  final String semanticsLabel;

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = reducedMotionOf(context);
    if (reduced) {
      _controller.stop();
      _started = false;
    } else if (!_started) {
      _started = true;
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.semanticsLabel,
      container: true,
      child: PopIn(
        child: ExcludeSemantics(
          child: _GuideRow(
            avatarGlyph: widget.avatarGlyph,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.white,
                border: AppDecorations.inkBorder,
                borderRadius: _guideBubbleShape,
              ),
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 5,
                  children: [
                    for (var i = 0; i < 3; i++) _Dot(phase: _phase(i)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Dots are offset by 150 ms, as in the mockup. Static dots when stopped.
  double _phase(int i) =>
      _controller.isAnimating ? (_controller.value - i * 0.15) % 1 : -1;
}

class _Dot extends StatelessWidget {
  const _Dot({required this.phase});

  /// 0..1 across one bounce; negative means "at rest".
  final double phase;

  @override
  Widget build(BuildContext context) {
    // Bounce peaks at 40% of the cycle and rests from 80%.
    final up = phase < 0 || phase > 0.8
        ? 0.0
        : (phase <= 0.4 ? phase / 0.4 : (0.8 - phase) / 0.4);
    return Opacity(
      opacity: phase < 0 ? 1 : 0.35 + 0.65 * up,
      child: Transform.translate(
        offset: Offset(0, -5 * up),
        child: Container(
          width: 7,
          height: 7,
          decoration: const BoxDecoration(
            color: AppColors.ink,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}
