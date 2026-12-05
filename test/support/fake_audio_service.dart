import 'package:nihongo_learn_app/services/audio_service.dart';

/// Records played paths without touching the audio platform channel.
///
/// Plays are also appended to [log] (as `play:<path>`), which a test can share
/// with a `FakeUiSoundService` to check ordering.
class FakeAudioService extends AudioService {
  FakeAudioService({List<String>? log}) : log = log ?? <String>[];

  final List<String> log;
  final played = <String>[];

  @override
  Future<void> play(String assetPath) async {
    played.add(assetPath);
    log.add('play:$assetPath');
  }

  @override
  Future<void> dispose() async {}
}
