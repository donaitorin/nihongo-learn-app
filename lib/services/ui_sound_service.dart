import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../data/asset_paths.dart';

/// Settings of the interface sounds.
abstract final class UiSoundConfig {
  /// Quieter than pronunciation audio (1.0), so chat tones never compete with
  /// the sound the learner came to hear.
  static const messageVolume = 0.45;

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
/// break a lesson. Tests subclass it and override the two methods.
class UiSoundService {
  UiSoundService();

  static final UiSoundService instance = UiSoundService();

  Future<AudioPool>? _sent;
  Future<AudioPool>? _received;

  Future<void> playMessageSent() =>
      _play(_sent ??= _pool(messageSentSound), messageSentSound);

  Future<void> playMessageReceived() =>
      _play(_received ??= _pool(messageReceivedSound), messageReceivedSound);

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

  Future<void> dispose() async {
    for (final pool in [_sent, _received]) {
      try {
        await (await pool)?.dispose();
      } on Object catch (error) {
        debugPrint('UiSoundService: dispose failed: $error');
      }
    }
    _sent = _received = null;
  }
}
