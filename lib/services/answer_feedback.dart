import 'dart:async';

import '../data/kana.dart';
import 'audio_service.dart';
import 'ui_sound_service.dart';

/// The sound side of confirming an answer: the correct or wrong tone right
/// away, then the pronunciation of the right answer after
/// [UiSoundConfig.answerPronunciationDelay], so the two never step on each
/// other. Tones use their own channel ([UiSoundService]) so neither kind cuts
/// the other. Reduced motion does not change any of this.
class AnswerFeedback {
  AnswerFeedback({
    required UiSoundService uiSounds,
    required AudioService audio,
    Duration delay = UiSoundConfig.answerPronunciationDelay,
  }) : _ui = uiSounds,
       _audio = audio,
       _delay = delay;

  final UiSoundService _ui;
  final AudioService _audio;
  final Duration _delay;
  Timer? _timer;
  bool _disposed = false;

  /// Plays the tone for [correct] now and [answer]'s pronunciation later.
  void confirm({required bool correct, required Kana answer}) {
    if (_disposed) return;
    _timer?.cancel();
    if (correct) {
      _ui.playCorrect();
    } else {
      _ui.playWrong();
    }
    _timer = Timer(_delay, () {
      _timer = null;
      if (!_disposed) _audio.play(answer.audioPath);
    });
  }

  /// Drops what is pending: cancels the delayed pronunciation if it has not
  /// played yet and stops a tone that is still sounding. Call it before the
  /// next question appears (its sound may autoplay) and when leaving.
  void stop() {
    _timer?.cancel();
    _timer = null;
    _ui.stopAnswerTones();
  }

  void dispose() {
    if (_disposed) return;
    stop();
    _disposed = true;
  }
}
