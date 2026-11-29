import 'dart:convert';
import 'dart:io';

import 'package:nihongo_learn_app/data/asset_paths.dart';
import 'package:nihongo_learn_app/models/lesson.dart';
import 'package:nihongo_learn_app/models/route_step.dart';
import 'package:nihongo_learn_app/services/content_loader.dart';

import 'file_asset_bundle.dart';

final testContentLoader = ContentLoader(bundle: FileAssetBundle());

Map<String, Object?> readJson(String path) =>
    json.decode(File(path).readAsStringSync()) as Map<String, Object?>;

Lesson loadLessonSync([String id = 'lesson_01']) =>
    Lesson.fromJson(readJson(lessonAsset(id)));

LearningRoute loadRouteSync() =>
    LearningRoute.fromJson(readJson(kanaRouteAsset));
