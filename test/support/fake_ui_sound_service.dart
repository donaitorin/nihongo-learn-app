import 'package:nihongo_learn_app/services/ui_sound_service.dart';

/// Counts interface sounds without touching the audio platform channel.
///
/// Every call is also appended to [log], which a test can share with a
/// `FakeAudioService` to check the order of tones and pronunciation.
class FakeUiSoundService extends UiSoundService {
  FakeUiSoundService({List<String>? log}) : log = log ?? <String>[];

  final List<String> log;
  int sent = 0;
  int received = 0;
  int correct = 0;
  int wrong = 0;
  int stops = 0;

  @override
  Future<void> playMessageSent() async {
    sent++;
    log.add('sent');
  }

  @override
  Future<void> playMessageReceived() async {
    received++;
    log.add('received');
  }

  @override
  Future<void> playCorrect() async {
    correct++;
    log.add('correct');
  }

  @override
  Future<void> playWrong() async {
    wrong++;
    log.add('wrong');
  }

  @override
  Future<void> stopAnswerTones() async {
    stops++;
    log.add('stop-tones');
  }

  @override
  Future<void> dispose() async {}
}
