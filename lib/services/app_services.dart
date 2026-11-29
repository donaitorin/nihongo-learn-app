import 'package:flutter/widgets.dart';

import 'audio_service.dart';
import 'content_loader.dart';
import 'ui_sound_service.dart';

/// Hands the shared services to the widget tree, so screens never build them
/// inside `build()` and tests can swap them.
class AppServices extends InheritedWidget {
  const AppServices({
    super.key,
    required this.contentLoader,
    required this.audioService,
    required this.uiSoundService,
    required super.child,
  });

  final ContentLoader contentLoader;
  final AudioService audioService;
  final UiSoundService uiSoundService;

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

  @override
  bool updateShouldNotify(AppServices oldWidget) =>
      contentLoader != oldWidget.contentLoader ||
      audioService != oldWidget.audioService ||
      uiSoundService != oldWidget.uiSoundService;
}
