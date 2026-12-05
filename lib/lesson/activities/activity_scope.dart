import 'package:flutter/widgets.dart';

import '../../data/kana.dart';
import '../../navigation/next_step.dart';

/// What the lesson player offers to every activity.
class ActivityScope {
  const ActivityScope({
    required this.onComplete,
    required this.onOpenTarget,
    required this.onRestart,
    this.onBackToRoute,
    this.nextStep = const NextStep.backToRoute(),
    this.onPlayKana,
    this.onPlayAudio,
  });

  /// Reports that the activity's gate is satisfied. Safe to call repeatedly.
  final VoidCallback onComplete;

  /// Opens a route target such as `screen:kana_menu`.
  final ValueChanged<String> onOpenTarget;

  /// Leaves the lesson for the route screen it was opened from.
  final VoidCallback? onBackToRoute;

  /// What follows this lesson in its route, for the summary card.
  final NextStep nextStep;

  /// Restarts the lesson from the first beat.
  final VoidCallback onRestart;

  /// Plays the pronunciation of a kana. Null when there is no audio (tests).
  final ValueChanged<Kana>? onPlayKana;

  /// Plays a bundled file by its path relative to `assets/`, for sounds that
  /// are not kana, such as words. Each new sound cuts the previous one.
  final ValueChanged<String>? onPlayAudio;
}

/// Reads a typed value out of an activity's JSON data.
extension ActivityData on Map<String, Object?> {
  String string(String key) => this[key]! as String;

  List<String> strings(String key) => [
    for (final v in this[key]! as List<Object?>) v! as String,
  ];

  int integer(String key) => this[key]! as int;
}
