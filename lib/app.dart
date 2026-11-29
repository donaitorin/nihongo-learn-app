import 'package:flutter/material.dart';

import 'data/app_info.dart';
import 'screens/home_screen.dart';
import 'services/app_services.dart';
import 'services/audio_service.dart';
import 'services/content_loader.dart';
import 'theme/app_theme.dart';

class NihongoApp extends StatelessWidget {
  const NihongoApp({
    super.key,
    this.contentLoader = const ContentLoader(),
    this.audioService,
  });

  final ContentLoader contentLoader;

  /// Defaults to [AudioService.instance]; tests pass a fake.
  final AudioService? audioService;

  @override
  Widget build(BuildContext context) {
    return AppServices(
      contentLoader: contentLoader,
      audioService: audioService ?? AudioService.instance,
      child: MaterialApp(
        title: appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const HomeScreen(),
      ),
    );
  }
}
