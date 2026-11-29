import 'dart:io';

import 'package:flutter/services.dart';

/// Loads the bundled fonts under the family names the theme uses.
///
/// flutter_test draws every glyph with the square "Ahem" font unless fonts are
/// loaded, which makes text far wider than on a device and hides layouts that
/// depend on the real text width.
Future<void> loadAppFonts() async {
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      loader.addFont(
        Future.value(
          ByteData.sublistView(File('assets/fonts/$f').readAsBytesSync()),
        ),
      );
    }
    await loader.load();
  }

  await load('DelaGothicOne', ['DelaGothicOne-Regular.ttf']);
  await load('MPlusRounded', [
    'MPLUSRounded1c-Regular.ttf',
    'MPLUSRounded1c-Bold.ttf',
    'MPLUSRounded1c-ExtraBold.ttf',
  ]);
  await load('KleeOne', ['KleeOne-SemiBold.ttf']);
}
