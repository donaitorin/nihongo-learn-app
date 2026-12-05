import 'package:flutter/widgets.dart';

import 'audio_service.dart';
import '../practice/practice_settings_store.dart';
import 'content_loader.dart';
import 'table_marks.dart';
import 'ui_sound_service.dart';

/// Hands the shared services to the widget tree, so screens never build them
/// inside `build()` and tests can swap them.
class AppServices extends InheritedWidget {
  const AppServices({
    super.key,
    required this.contentLoader,
    required this.audioService,
    required this.uiSoundService,
    required this.tableMarks,
    required this.practiceSettings,
    required super.child,
  });

  final ContentLoader contentLoader;
  final AudioService audioService;
  final UiSoundService uiSoundService;
  final TableMarks tableMarks;
  final PracticeSettingsStore practiceSettings;

  static const _fallback = ContentLoader();

  /// Safe to call from `initState`: it does not subscribe to changes.
  static ContentLoader contentLoaderOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppServices>()?.contentLoader ??
      _fallback;

  static AudioService audioServiceOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppServices>()?.audioService ??
      AudioService.instance;

  static UiSoundService uiSoundServiceOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppServices>()?.uiSoundService ??
      UiSoundService.instance;

  /// Null outside the app (a table screen shown alone in a test).
  static TableMarks? tableMarksOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppServices>()?.tableMarks;

  /// Null outside the app (a practice screen shown alone in a test).
  static PracticeSettingsStore? practiceSettingsOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppServices>()?.practiceSettings;

  @override
  bool updateShouldNotify(AppServices oldWidget) =>
      contentLoader != oldWidget.contentLoader ||
      audioService != oldWidget.audioService ||
      uiSoundService != oldWidget.uiSoundService ||
      tableMarks != oldWidget.tableMarks ||
      practiceSettings != oldWidget.practiceSettings;
}
