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

  Future<AudioPool> _pool(String path) => AudioPool.createFromAsset(
    path: path,
    maxPlayers: UiSoundConfig.maxPlayers,
    playerMode: PlayerMode.lowLatency,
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
