import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../data/asset_paths.dart';

/// Settings of the interface sounds.
abstract final class UiSoundConfig {
  /// Quieter than pronunciation audio (1.0), so chat tones never compete with
  /// the sound the learner came to hear.
  static const messageVolume = 0.45;

  /// Correct / wrong answer tones. Same level as the chat tones for now.
  static const answerVolume = 0.45;

  /// Wait between the answer tone and the pronunciation of the right answer,
  /// so the two do not step on each other. The main hit of the tones lasts
  /// about 0.3 s; this value is provisional and is tuned by ear.
  static const answerPronunciationDelay = Duration(milliseconds: 500);

  /// Wait before the prompt of a new listening question plays by itself, so
  /// the learner is looking at the question when the sound starts. Audio
  /// pacing, not an animation: reduced motion does not shorten it. The replay
  /// button plays at once.
  static const listeningAutoplayDelay = Duration(milliseconds: 700);

  /// Players kept ready per sound; overlapping messages use more.
  static const maxPlayers = 2;

  /// Audio context for the tone players on [platform].
  ///
  /// On Android every player requests audio focus by default, and a new
  /// request makes the previous holder pause itself (`AUDIOFOCUS_LOSS`): a
  /// tone would cut the pronunciation that is playing, and the next
  /// pronunciation would cut the tone. Tones therefore request no focus.
  ///
  /// Returns null elsewhere on purpose: on iOS `setAudioContext` rewrites the
  /// app-wide audio session, which would also change pronunciation playback.
  static AudioContext? audioContextFor(TargetPlatform platform) {
    if (platform != TargetPlatform.android) return null;
    return AudioContext(
      android: const AudioContextAndroid(audioFocus: AndroidAudioFocus.none),
    );
  }
}

/// Plays short interface sounds, apart from [AudioService] so neither cuts the
/// other: pool players are independent of the pronunciation player.
///
/// The pools load lazily and swallow errors, since a missing tone must never
/// break a lesson. Tests subclass it and override the play and stop methods.
class UiSoundService {
  UiSoundService();

  static final UiSoundService instance = UiSoundService();

  Future<AudioPool>? _sent;
  Future<AudioPool>? _received;
  Future<AudioPool>? _correct;
  Future<AudioPool>? _wrong;
  final _answerStops = <Future<void> Function()>[];

  Future<void> playMessageSent() =>
      _play(_sent ??= _pool(messageSentSound), messageSentSound);

  Future<void> playMessageReceived() =>
      _play(_received ??= _pool(messageReceivedSound), messageReceivedSound);

  Future<void> playCorrect() =>
      _playAnswer(_correct ??= _pool(correctAnswerSound), correctAnswerSound);

  Future<void> playWrong() =>
      _playAnswer(_wrong ??= _pool(wrongAnswerSound), wrongAnswerSound);

  /// Stops any answer tone that is still sounding. Chat tones are left alone.
  Future<void> stopAnswerTones() async {
    final stops = List.of(_answerStops);
    _answerStops.clear();
    for (final stop in stops) {
      try {
        await stop();
      } on Object catch (error) {
        debugPrint('UiSoundService: could not stop an answer tone: $error');
      }
    }
  }

  // `create` instead of `createFromAsset`: only `create` takes an audioContext.
  Future<AudioPool> _pool(String path) => AudioPool.create(
    source: AssetSource(path),
    maxPlayers: UiSoundConfig.maxPlayers,
    playerMode: PlayerMode.lowLatency,
    audioContext: UiSoundConfig.audioContextFor(defaultTargetPlatform),
  );

  Future<void> _play(Future<AudioPool> pool, String path) async {
    try {
      await (await pool).start(volume: UiSoundConfig.messageVolume);
    } on Object catch (error) {
      debugPrint('UiSoundService: could not play $path: $error');
    }
  }

  Future<void> _playAnswer(Future<AudioPool> pool, String path) async {
    try {
      final stop = await (await pool).start(volume: UiSoundConfig.answerVolume);
      _answerStops.add(stop);
    } on Object catch (error) {
      debugPrint('UiSoundService: could not play $path: $error');
    }
  }

  Future<void> dispose() async {
    _answerStops.clear();
    for (final pool in [_sent, _received, _correct, _wrong]) {
      try {
        await (await pool)?.dispose();
      } on Object catch (error) {
        debugPrint('UiSoundService: dispose failed: $error');
      }
    }
    _sent = _received = _correct = _wrong = null;
  }
}
