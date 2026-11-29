import 'dart:convert';

import 'package:flutter/services.dart';

import '../data/asset_paths.dart';
import '../models/lesson.dart';
import '../models/route_step.dart';

/// Reads the JSON content (routes and lessons) from the asset bundle.
/// Tests pass their own [AssetBundle].
class ContentLoader {
  const ContentLoader({AssetBundle? bundle}) : _bundle = bundle;

  final AssetBundle? _bundle;

  AssetBundle get _effectiveBundle => _bundle ?? rootBundle;

  Future<Map<String, Object?>> _readJson(String asset) async {
    final text = await _effectiveBundle.loadString(asset);
    return json.decode(text) as Map<String, Object?>;
  }

  Future<LearningRoute> loadKanaRoute() async =>
      LearningRoute.fromJson(await _readJson(kanaRouteAsset));

  Future<Lesson> loadLesson(String lessonId) async =>
      Lesson.fromJson(await _readJson(lessonAsset(lessonId)));
}
