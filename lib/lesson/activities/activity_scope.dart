import 'package:flutter/widgets.dart';

import '../../data/kana.dart';

/// What the lesson player offers to every activity.
class ActivityScope {
  const ActivityScope({
    required this.onComplete,
    required this.onOpenTarget,
    required this.onRestart,
    this.onPlayKana,
  });

  /// Reports that the activity's gate is satisfied. Safe to call repeatedly.
  final VoidCallback onComplete;

  /// Opens a route target such as `screen:kana_menu`.
  final ValueChanged<String> onOpenTarget;

  /// Restarts the lesson from the first beat.
  final VoidCallback onRestart;

  /// Plays the pronunciation of a kana. Null until audio is wired in.
  // TODO(audio): pass `(kana) => audioService.play(kana.audioPath)` from the
  // lesson screen; every kana of the lesson already has its mp3.
  final ValueChanged<Kana>? onPlayKana;
}

/// Reads a typed value out of an activity's JSON data.
extension ActivityData on Map<String, Object?> {
  String string(String key) => this[key]! as String;

  List<String> strings(String key) => [
    for (final v in this[key]! as List<Object?>) v! as String,
  ];

  int integer(String key) => this[key]! as int;
}
