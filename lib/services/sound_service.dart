import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

enum GameSound { tap, pop, blocked, win, lose }

/// Plays the bundled generated tones (assets/audio/*.wav, created by
/// tool/generate_sounds.py — no copyrighted assets). Every call is
/// guarded so a missing platform channel can never break gameplay.
class SoundService {
  SoundService({required this.enabled, this.volume});

  /// Reads the live sound setting.
  final bool Function() enabled;

  /// Reads the live volume setting (0.0–1.0), if provided.
  final double Function()? volume;

  // Created lazily on first play so merely constructing the service
  // (e.g. in tests with sound off) touches no platform channel.
  AudioPlayer? _player;

  static const _files = {
    GameSound.tap: 'audio/tap.wav',
    GameSound.pop: 'audio/pop.wav',
    GameSound.blocked: 'audio/blocked.wav',
    GameSound.win: 'audio/win.wav',
    GameSound.lose: 'audio/lose.wav',
  };

  Future<void> play(GameSound sound) async {
    if (!enabled()) return;
    try {
      final player = _player ??= AudioPlayer();
      await player.setVolume((volume?.call() ?? 1.0).clamp(0.0, 1.0));
      await player.stop();
      await player.play(AssetSource(_files[sound]!));
    } catch (e) {
      debugPrint('SoundService: $e');
    }
  }

  Future<void> dispose() async {
    try {
      await _player?.dispose();
    } catch (_) {
      // Nothing to clean up if the platform side never started.
    }
  }
}
