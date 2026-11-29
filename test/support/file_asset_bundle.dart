import 'dart:io';

import 'package:flutter/services.dart';

/// Reads assets straight from the project folder. `rootBundle` needs real I/O
/// that never completes inside a widget test's fake clock. It does not cache: a
/// cached future from one test's fake zone would stall the next test.
class FileAssetBundle extends AssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(File(key).readAsBytesSync());
}
