import 'package:flutter/widgets.dart';

/// Scale-up with a small overshoot, used when a value is revealed.
/// Pass [Duration.zero] (see `motionDuration`) to skip the motion.
class Bump extends StatelessWidget {
  const Bump({super.key, required this.child, required this.duration});

  final Widget child;
  final Duration duration;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0.6, end: 1),
    duration: duration,
    curve: Curves.easeOutBack,
    builder: (context, scale, child) =>
        Transform.scale(scale: scale, child: child),
    child: child,
  );
}
