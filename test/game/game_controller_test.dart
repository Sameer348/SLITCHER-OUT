import 'package:flutter_test/flutter_test.dart';
import 'package:slither_out/game/game_controller.dart';
import 'package:slither_out/models/snake_model.dart';
import 'package:slither_out/services/haptic_service.dart';
import 'package:slither_out/services/sound_service.dart';

import '../helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late double now;
  late GameController c;
  var wins = 0;

  void advance(double seconds) {
    final end = now + seconds;
    while (now < end) {
      now += 1 / 60;
      c.animator.tick(now);
    }
  }

  setUp(() {
    now = 0;
    wins = 0;
    c = GameController(
      level: level(5, 5, [
        snake(0, [
          [2, 3],
          [2, 4],
        ], Direction.up),
        snake(1, [
          [2, 1],
          [3, 1],
        ], Direction.left),
      ]),
      sound: SoundService()..soundEnabled = false,
      haptics: HapticService()..enabled = false,
    )..onWin = () => wins++;
  });

  tearDown(() => c.dispose());

  test(
    'tapping a cell moves the snake there; win fires after the slide ends',
    () {
      c.tapAt(3.5, 1.5); // snake 1
      expect(c.remaining, 1);
      expect(c.animator.isBusy(1), isTrue);
      advance(2);
      expect(c.animator.visuals[1]!.gone, isTrue);
      c.tapAt(2.5, 4.5); // snake 0
      expect(c.engine.isComplete, isTrue);
      expect(wins, 0, reason: 'waits for the escape animation');
      advance(2);
      expect(wins, 1);
      expect(c.won, isTrue);
      expect(c.stars, 3);
    },
  );

  test('blocked tap bumps and returns to rest', () {
    c.tapSnake(0);
    expect(c.mistakes, 1);
    expect(c.animator.isBusy(0), isTrue);
    advance(0.1);
    expect(c.animator.visuals[0]!.offset, greaterThan(0));
    advance(1);
    expect(c.animator.visuals[0]!.offset, 0);
    expect(c.animator.isBusy(0), isFalse);
  });

  test('taps during a bump are ignored', () {
    c.tapSnake(0);
    c.tapSnake(0);
    expect(c.mistakes, 1);
  });

  test('undo slides a snake back in', () {
    c.tapSnake(1);
    advance(2);
    c.undo();
    expect(c.remaining, 2);
    expect(c.animator.visuals[1]!.gone, isFalse);
    advance(2);
    expect(c.animator.visuals[1]!.offset, 0);
  });

  test('restart puts everything back', () {
    c.tapSnake(1);
    c.tapSnake(0);
    advance(3);
    c.restart();
    expect(c.remaining, 2);
    expect(c.won, isFalse);
    expect(
      c.animator.visuals.values.every((v) => !v.gone && v.offset == 0),
      isTrue,
    );
  });

  test('path vision shows the route instead of moving', () {
    c.armVision();
    c.tapSnake(0);
    expect(c.remaining, 2);
    expect(c.mistakes, 0);
    expect(c.animator.vision?.snakeId, 0);
    expect(c.animator.vision?.check.blockingSnakeId, 1);
    advance(3);
    expect(c.animator.vision, isNull);
  });

  test('hint highlights a free snake', () {
    c.hint();
    expect(c.animator.hintSnake, 1);
    advance(3);
    expect(c.animator.hintSnake, isNull);
  });

  test('near-miss taps still find the closest snake', () {
    expect(c.snakeNear(2.5, 2.9), 0); // just above snake 0's head cell
    expect(c.snakeNear(0.2, 0.2), isNull);
  });
}
