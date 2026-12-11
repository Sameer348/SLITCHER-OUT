import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:slither_out/services/local_storage_service.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('fresh install: level 1 unlocked, defaults on', () async {
    final s = await LocalStorageService.create(totalLevels: 100);
    expect(s.highestUnlocked, 1);
    expect(s.currentLevel, 1);
    expect(s.isUnlocked(1), isTrue);
    expect(s.isUnlocked(2), isFalse);
    expect(s.soundOn && s.musicOn && s.hapticsOn, isTrue);
  });

  test(
    'completing a level unlocks the next and keeps the best stars',
    () async {
      final s = await LocalStorageService.create(totalLevels: 100);
      await s.completeLevel(1, 2);
      expect(s.isUnlocked(2), isTrue);
      expect(s.currentLevel, 2);
      await s.completeLevel(1, 1);
      expect(s.starsFor(1), 2);
      await s.completeLevel(1, 3);
      expect(s.starsFor(1), 3);
      expect(s.totalStars, 3);
    },
  );

  test('replaying an old level does not change the unlock frontier', () async {
    final s = await LocalStorageService.create(totalLevels: 100);
    for (var i = 1; i <= 5; i++) {
      await s.completeLevel(i, 3);
    }
    await s.completeLevel(2, 1);
    expect(s.highestUnlocked, 6);
    expect(s.currentLevel, 6);
  });

  test('progress and settings survive an app restart', () async {
    final s = await LocalStorageService.create(totalLevels: 100);
    await s.completeLevel(1, 3);
    await s.completeLevel(2, 1);
    await s.setSound(false);
    await s.setHaptics(false);
    await s.setMusic(false);
    await s.setLastPlayed(3);

    final again = await LocalStorageService.create(totalLevels: 100);
    expect(again.starsFor(1), 3);
    expect(again.starsFor(2), 1);
    expect(again.highestUnlocked, 3);
    expect(again.lastPlayed, 3);
    expect(again.soundOn, isFalse);
    expect(again.hapticsOn, isFalse);
    expect(again.musicOn, isFalse);
  });

  test('last level does not unlock past the end', () async {
    final s = await LocalStorageService.create(totalLevels: 3);
    for (var i = 1; i <= 3; i++) {
      await s.completeLevel(i, 3);
    }
    expect(s.highestUnlocked, 3);
    expect(s.allCompleted, isTrue);
    expect(s.currentLevel, 3);
  });

  test('reset clears progress but keeps settings', () async {
    final s = await LocalStorageService.create(totalLevels: 100);
    await s.completeLevel(1, 3);
    await s.setSound(false);
    await s.resetProgress();
    expect(s.completedCount, 0);
    expect(s.highestUnlocked, 1);
    expect(s.soundOn, isFalse);
    final again = await LocalStorageService.create(totalLevels: 100);
    expect(again.completedCount, 0);
  });

  test('corrupt saved data falls back safely', () async {
    SharedPreferences.setMockInitialValues({
      'progress.stars': '{not json',
      'progress.unlocked': 999,
    });
    final s = await LocalStorageService.create(totalLevels: 100);
    expect(s.completedCount, 0);
    expect(s.highestUnlocked, 100);
  });
}
