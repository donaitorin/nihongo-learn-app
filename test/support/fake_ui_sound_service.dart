import 'package:nihongo_learn_app/services/ui_sound_service.dart';

/// Counts interface sounds without touching the audio platform channel.
class FakeUiSoundService extends UiSoundService {
  int sent = 0;
  int received = 0;

  @override
  Future<void> playMessageSent() async => sent++;

  @override
  Future<void> playMessageReceived() async => received++;

  @override
  Future<void> dispose() async {}
}
