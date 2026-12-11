import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Sound effects.
enum Sfx { tap, slither, bump, undo, hint, success, star, vision }

/// Plays the bundled sounds through a tiny native bridge
/// (ios/Runner/AudioBridge.swift, AVAudioPlayer). Audio files ship inside
/// the app: nothing is streamed or downloaded. The iOS audio session is
/// "ambient", so game sounds mix with the player's own music and respect
/// the silent switch.
class SoundService {
  SoundService({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('slither_out/audio');

  final MethodChannel _channel;
  bool soundEnabled = true;
  bool _musicEnabled = true;
  bool _inBackground = false;

  bool get musicEnabled => _musicEnabled;

  Future<void> play(Sfx sfx) async {
    if (!soundEnabled) return;
    await _invoke('play', sfx.name);
  }

  Future<void> setMusicEnabled(bool enabled) async {
    _musicEnabled = enabled;
    await _syncMusic();
  }

  /// Pauses music while the app is in the background.
  Future<void> setInBackground(bool background) async {
    _inBackground = background;
    await _syncMusic();
  }

  Future<void> _syncMusic() =>
      _invoke(_musicEnabled && !_inBackground ? 'musicStart' : 'musicStop');

  Future<void> _invoke(String method, [Object? args]) async {
    try {
      await _channel.invokeMethod<void>(method, args);
    } on MissingPluginException {
      // No native audio (tests, or a platform without the bridge): silent.
    } on PlatformException catch (e) {
      debugPrint('Audio error: ${e.message}');
    }
  }
}
