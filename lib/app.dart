import 'package:flutter/material.dart';

import 'data/app_info.dart';
import 'screens/home_screen.dart';
import 'services/app_services.dart';
import 'services/content_loader.dart';
import 'theme/app_theme.dart';

class NihongoApp extends StatelessWidget {
  const NihongoApp({super.key, this.contentLoader = const ContentLoader()});

  final ContentLoader contentLoader;

  @override
  Widget build(BuildContext context) {
    return AppServices(
      contentLoader: contentLoader,
      child: MaterialApp(
        title: appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const HomeScreen(),
      ),
    );
  }
}
