import 'package:flutter/material.dart';

import '../models/route_step.dart';
import '../screens/kana_menu_screen.dart';
import '../screens/lesson_screen.dart';

/// Opens what a route step (or a lesson's last card) points to.
///
/// With [replace] the current screen leaves the stack, so going back from the
/// destination lands where the current screen was opened from.
Future<void> openStepTarget(
  BuildContext context,
  String target, {
  bool replace = false,
}) {
  final parsed = StepTarget.parse(target);
  final Widget screen = switch ((parsed.kind, parsed.id)) {
    (StepTarget.lessonKind, final id) => LessonScreen(lessonId: id),
    (StepTarget.screenKind, 'kana_menu') => const KanaMenuScreen(),
    _ => throw FormatException('Unknown target "$target"'),
  };
  final route = MaterialPageRoute<void>(builder: (_) => screen);
  final navigator = Navigator.of(context);
  return replace ? navigator.pushReplacement(route) : navigator.push(route);
}
