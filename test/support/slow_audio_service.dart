import 'dart:async';

import 'fake_audio_service.dart';

/// A fake whose sound keeps "playing" until [finish] is called, so a test can
/// look at the screen while something is sounding.
class SlowAudioService extends FakeAudioService {
  SlowAudioService({super.log});

  Completer<void>? _current;

  @override
  Future<void> play(String assetPath) {
    _current?.complete();
    final completer = _current = Completer<void>();
    played.add(assetPath);
    log.add('play:$assetPath');
    return completer.future;
  }

  void finish() => _current?.complete();
}
