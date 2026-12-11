import 'package:flutter/widgets.dart';

import 'haptic_service.dart';
import 'level_repository.dart';
import 'local_storage_service.dart';
import 'sound_service.dart';

/// Everything the screens need, created once at start-up.
class AppServices {
  AppServices({
    required this.storage,
    required this.levels,
    required this.sound,
    required this.haptics,
  }) {
    _applySettings();
    storage.addListener(_applySettings);
  }

  final LocalStorageService storage;
  final LevelRepository levels;
  final SoundService sound;
  final HapticService haptics;

  void _applySettings() {
    sound.soundEnabled = storage.soundOn;
    haptics.enabled = storage.hapticsOn;
    if (sound.musicEnabled != storage.musicOn) {
      sound.setMusicEnabled(storage.musicOn);
    }
  }

  static Future<AppServices> create() async {
    final levels = await LevelRepository.load();
    final storage = await LocalStorageService.create(totalLevels: levels.count);
    final services = AppServices(
      storage: storage,
      levels: levels,
      sound: SoundService(),
      haptics: HapticService(),
    );
    await services.sound.setMusicEnabled(storage.musicOn);
    return services;
  }
}

/// Makes [AppServices] available to the widget tree.
class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.services, required super.child});

  final AppServices services;

  static AppServices of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope missing');
    return scope!.services;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) => services != oldWidget.services;
}
