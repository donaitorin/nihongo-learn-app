import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nihongo_learn_app/services/ui_sound_service.dart';

void main() {
  group('UiSoundConfig.audioContextFor', () {
    test('Android tones request no audio focus, so they never cut speech', () {
      final context = UiSoundConfig.audioContextFor(TargetPlatform.android);
      expect(context, isNotNull);
      expect(context!.android.audioFocus, AndroidAudioFocus.none);
    });

    test('other platforms keep the default context untouched', () {
      // On iOS setAudioContext rewrites the app-wide session, which would also
      // change how pronunciation plays.
      for (final platform in TargetPlatform.values.where(
        (p) => p != TargetPlatform.android,
      )) {
        expect(
          UiSoundConfig.audioContextFor(platform),
          isNull,
          reason: '$platform',
        );
      }
    });
  });
}
