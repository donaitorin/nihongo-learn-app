import 'package:flutter/widgets.dart';

import 'content_loader.dart';

/// Hands the shared services to the widget tree, so screens never build them
/// inside `build()` and tests can swap them.
class AppServices extends InheritedWidget {
  const AppServices({
    super.key,
    required this.contentLoader,
    required super.child,
  });

  final ContentLoader contentLoader;

  static const _fallback = ContentLoader();

  /// Safe to call from `initState`: it does not subscribe to changes.
  static ContentLoader contentLoaderOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppServices>()?.contentLoader ??
      _fallback;

  @override
  bool updateShouldNotify(AppServices oldWidget) =>
      contentLoader != oldWidget.contentLoader;
}
