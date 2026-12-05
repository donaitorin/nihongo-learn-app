import 'package:flutter_test/flutter_test.dart';
import 'package:nihongo_learn_app/data/kana.dart';
import 'package:nihongo_learn_app/models/syllabary.dart';
import 'package:nihongo_learn_app/services/answer_feedback.dart';
import 'package:nihongo_learn_app/services/ui_sound_service.dart';

import '../support/fake_audio_service.dart';
import '../support/fake_ui_sound_service.dart';

void main() {
  const delay = Duration(milliseconds: 500);
  final ka = kanaFor(Syllabary.hiragana, 'ka')!;
  final log = <String>[];
  late FakeUiSoundService ui;
  late FakeAudioService audio;
  late AnswerFeedback feedback;

  setUp(() {
    log.clear();
    ui = FakeUiSoundService(log: log);
    audio = FakeAudioService(log: log);
    feedback = AnswerFeedback(uiSounds: ui, audio: audio, delay: delay);
  });

  test('the default delay comes from the config', () {
    expect(UiSoundConfig.answerPronunciationDelay, delay);
  });

  testWidgets('right answer: one correct tone, then the pronunciation', (
    tester,
  ) async {
    feedback.confirm(correct: true, answer: ka);
    expect(log, ['correct']);
    await tester.pump(delay - const Duration(milliseconds: 1));
    expect(audio.played, isEmpty);
    await tester.pump(const Duration(milliseconds: 1));
    expect(log, ['correct', 'play:audio/kana/ka.mp3']);
    expect((ui.correct, ui.wrong), (1, 0));
  });

  testWidgets('wrong answer: one wrong tone, then the right pronunciation', (
    tester,
  ) async {
    feedback.confirm(correct: false, answer: ka);
    await tester.pump(delay);
    expect(log, ['wrong', 'play:audio/kana/ka.mp3']);
    expect((ui.correct, ui.wrong), (0, 1));
  });

  testWidgets('stop cancels the pending pronunciation and the tone', (
    tester,
  ) async {
    feedback.confirm(correct: true, answer: ka);
    feedback.stop();
    await tester.pump(delay * 2);
    expect(audio.played, isEmpty);
    expect(ui.stops, 1);
    expect(log, ['correct', 'stop-tones']);
  });

  testWidgets('stop after the pronunciation played still stops the tone', (
    tester,
  ) async {
    feedback.confirm(correct: false, answer: ka);
    await tester.pump(delay);
    feedback.stop();
    expect(audio.played, hasLength(1));
    expect(ui.stops, 1);
  });

  testWidgets('a new confirm replaces the pending pronunciation', (
    tester,
  ) async {
    final ga = kanaFor(Syllabary.hiragana, 'ga')!;
    feedback.confirm(correct: true, answer: ka);
    await tester.pump(const Duration(milliseconds: 200));
    feedback.confirm(correct: true, answer: ga);
    await tester.pump(delay);
    expect(audio.played, ['audio/kana/ga.mp3']);
  });

  testWidgets('dispose stops everything and nothing plays afterwards', (
    tester,
  ) async {
    feedback.confirm(correct: true, answer: ka);
    feedback.dispose();
    await tester.pump(delay * 2);
    expect(audio.played, isEmpty);
    expect(ui.stops, 1);
    feedback.confirm(correct: true, answer: ka);
    await tester.pump(delay * 2);
    expect((ui.correct, ui.wrong), (1, 0));
    expect(audio.played, isEmpty);
    feedback.dispose();
    expect(ui.stops, 1, reason: 'dispose twice is harmless');
  });
}
