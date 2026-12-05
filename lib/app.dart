import 'package:flutter/material.dart';

import 'data/app_info.dart';
import 'screens/home_screen.dart';
import 'practice/practice_settings_store.dart';
import 'services/app_services.dart';
import 'services/audio_service.dart';
import 'services/ui_sound_service.dart';
import 'services/content_loader.dart';
import 'services/table_marks.dart';
import 'theme/app_theme.dart';

class NihongoApp extends StatefulWidget {
  const NihongoApp({
    super.key,
    this.contentLoader = const ContentLoader(),
    this.audioService,
    this.uiSoundService,
    this.tableMarks,
    this.practiceSettings,
  });

  final ContentLoader contentLoader;

  /// Defaults to [AudioService.instance]; tests pass a fake.
  final AudioService? audioService;

  /// Defaults to [UiSoundService.instance]; tests pass a fake.
  final UiSoundService? uiSoundService;

  /// Defaults to a new one owned by the app; tests may pass theirs.
  final TableMarks? tableMarks;

  /// Defaults to a new one owned by the app; tests may pass theirs.
  final PracticeSettingsStore? practiceSettings;

  @override
  State<NihongoApp> createState() => _NihongoAppState();
}

class _NihongoAppState extends State<NihongoApp> {
  // Owned here so both practice tables share it for the whole session.
  late final TableMarks _tableMarks = widget.tableMarks ?? TableMarks();
  late final PracticeSettingsStore _practiceSettings =
      widget.practiceSettings ?? PracticeSettingsStore();

  @override
  void dispose() {
    if (widget.tableMarks == null) _tableMarks.dispose();
    if (widget.practiceSettings == null) _practiceSettings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppServices(
      contentLoader: widget.contentLoader,
      audioService: widget.audioService ?? AudioService.instance,
      uiSoundService: widget.uiSoundService ?? UiSoundService.instance,
      tableMarks: _tableMarks,
      practiceSettings: _practiceSettings,
      child: MaterialApp(
        title: appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const HomeScreen(),
      ),
    );
  }
}
