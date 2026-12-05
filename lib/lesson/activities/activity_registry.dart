import 'package:flutter/widgets.dart';

import 'activity_scope.dart';
import 'mark_rows_activity.dart';
import 'mark_selector_activity.dart';
import 'merge_activity.dart';
import 'quiz_activity.dart';
import 'script_toggle_activity.dart';
import 'stamp_activity.dart';
import 'summary_activity.dart';
import 'syllable_builder_activity.dart';
import 'vowels_activity.dart';
import 'word_reveal_activity.dart';

typedef ActivityBuilder =
    Widget Function(Map<String, Object?> data, ActivityScope scope);

/// Activity ids a lesson script may use, and the widget each one builds.
/// Adding an activity means adding one widget and one line here.
final Map<String, ActivityBuilder> activityBuilders = {
  'merge': MergeActivity.fromData,
  'vowels': VowelsActivity.fromData,
  'syllable_builder': SyllableBuilderActivity.fromData,
  'script_toggle': ScriptToggleActivity.fromData,
  'word_reveal': WordRevealActivity.fromData,
  'quiz': QuizActivity.fromData,
  'stamp': StampActivity.fromData,
  'mark_rows': MarkRowsActivity.fromData,
  'mark_selector': MarkSelectorActivity.fromData,
  'summary': SummaryActivity.fromData,
};
