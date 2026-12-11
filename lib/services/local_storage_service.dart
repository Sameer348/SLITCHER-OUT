import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Saves progress and settings on this device only (NSUserDefaults on iOS
/// via shared_preferences). Nothing here ever leaves the device.
///
/// Stored keys: completed levels with their best stars, the furthest
/// unlocked level, the level last played, and the sound, music and haptic
/// switches. No personal information is stored.
class LocalStorageService extends ChangeNotifier {
  LocalStorageService._(this._prefs, this.totalLevels) {
    _load();
  }

  static Future<LocalStorageService> create({required int totalLevels}) async {
    final prefs = await SharedPreferences.getInstance();
    return LocalStorageService._(prefs, totalLevels);
  }

  static const _kStars = 'progress.stars';
  static const _kUnlocked = 'progress.unlocked';
  static const _kLastPlayed = 'progress.lastPlayed';
  static const _kSound = 'settings.sound';
  static const _kMusic = 'settings.music';
  static const _kHaptics = 'settings.haptics';

  final SharedPreferences _prefs;
  final int totalLevels;

  final Map<int, int> _stars = {};
  int _unlocked = 1;
  int _lastPlayed = 1;
  bool _sound = true;
  bool _music = true;
  bool _haptics = true;

  void _load() {
    final raw = _prefs.getString(_kStars);
    if (raw != null) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        map.forEach((k, v) {
          final level = int.tryParse(k);
          if (level != null && v is num) _stars[level] = v.toInt().clamp(1, 3);
        });
      } on FormatException {
        // Corrupt data: start fresh rather than crash.
        _stars.clear();
      }
    }
    _unlocked = (_prefs.getInt(_kUnlocked) ?? 1).clamp(1, totalLevels);
    // Never lock a level the player has already finished.
    for (final level in _stars.keys) {
      if (level + 1 > _unlocked) _unlocked = (level + 1).clamp(1, totalLevels);
    }
    _lastPlayed = (_prefs.getInt(_kLastPlayed) ?? 1).clamp(1, _unlocked);
    _sound = _prefs.getBool(_kSound) ?? true;
    _music = _prefs.getBool(_kMusic) ?? true;
    _haptics = _prefs.getBool(_kHaptics) ?? true;
  }

  // ---- Progress -----------------------------------------------------------

  int get highestUnlocked => _unlocked;
  int get completedCount => _stars.length;
  int get totalStars => _stars.values.fold(0, (a, b) => a + b);
  int get lastPlayed => _lastPlayed;

  bool isUnlocked(int level) => level >= 1 && level <= _unlocked;
  bool isCompleted(int level) => _stars.containsKey(level);
  int starsFor(int level) => _stars[level] ?? 0;

  /// The level the Play button opens: the first unlocked level not yet
  /// completed, or the last level once everything is done.
  int get currentLevel {
    for (var i = 1; i <= _unlocked; i++) {
      if (!_stars.containsKey(i)) return i;
    }
    return _unlocked;
  }

  bool get allCompleted => _stars.length >= totalLevels;

  /// Records a win (keeping the best star count) and unlocks the next level.
  Future<void> completeLevel(int level, int stars) async {
    final best = _stars[level] ?? 0;
    if (stars > best) _stars[level] = stars.clamp(1, 3);
    if (level + 1 > _unlocked && level < totalLevels) _unlocked = level + 1;
    notifyListeners();
    await _prefs.setString(
      _kStars,
      jsonEncode({for (final e in _stars.entries) '${e.key}': e.value}),
    );
    await _prefs.setInt(_kUnlocked, _unlocked);
  }

  Future<void> setLastPlayed(int level) async {
    _lastPlayed = level;
    await _prefs.setInt(_kLastPlayed, level);
  }

  Future<void> resetProgress() async {
    _stars.clear();
    _unlocked = 1;
    _lastPlayed = 1;
    notifyListeners();
    await _prefs.remove(_kStars);
    await _prefs.remove(_kUnlocked);
    await _prefs.remove(_kLastPlayed);
  }

  // ---- Settings -----------------------------------------------------------

  bool get soundOn => _sound;
  bool get musicOn => _music;
  bool get hapticsOn => _haptics;

  Future<void> setSound(bool v) async {
    _sound = v;
    notifyListeners();
    await _prefs.setBool(_kSound, v);
  }

  Future<void> setMusic(bool v) async {
    _music = v;
    notifyListeners();
    await _prefs.setBool(_kMusic, v);
  }

  Future<void> setHaptics(bool v) async {
    _haptics = v;
    notifyListeners();
    await _prefs.setBool(_kHaptics, v);
  }
}
