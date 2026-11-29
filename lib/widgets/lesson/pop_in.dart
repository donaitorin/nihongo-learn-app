import 'package:flutter/widgets.dart';

import 'motion.dart';

/// Entrance animation shared by bubbles, cards and chips: fades in while
/// rising and settling with a small overshoot. Shows the child as is when
/// animations are disabled.
class PopIn extends StatefulWidget {
  const PopIn({
    super.key,
    required this.child,
    this.alignment = Alignment.bottomLeft,
    this.delay = Duration.zero,
  });

  final Widget child;

  /// Scale origin, so bubbles grow from their tail.
  final Alignment alignment;
  final Duration delay;

  @override
  State<PopIn> createState() => _PopInState();
}

class _PopInState extends State<PopIn> with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 450);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _duration + widget.delay,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (reducedMotionOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = _duration + widget.delay;
    final start = widget.delay.inMilliseconds / total.inMilliseconds;
    final curve = CurvedAnimation(
      parent: _controller,
      curve: Interval(start, 1, curve: Curves.easeOutBack),
    );
    return AnimatedBuilder(
      animation: curve,
      child: widget.child,
      builder: (context, child) {
        final t = curve.value;
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 10 * (1 - t)),
            child: Transform.scale(
              scale: 0.92 + 0.08 * t,
              alignment: widget.alignment,
              child: child,
            ),
          ),
        );
      },
    );
  }
}
