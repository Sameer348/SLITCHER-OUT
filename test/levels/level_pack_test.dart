import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:slither_out/game/engine/game_engine.dart';
import 'package:slither_out/game/engine/level_generator.dart';
import 'package:slither_out/game/engine/level_validator.dart';
import 'package:slither_out/models/level_model.dart';
import 'package:slither_out/services/level_repository.dart';

void main() {
  final repo = LevelRepository.parse(
    File('assets/levels/levels.json').readAsStringSync(),
  );

  test('ships at least 100 levels numbered 1..n', () {
    expect(repo.count, greaterThanOrEqualTo(100));
    for (var i = 0; i < repo.count; i++) {
      expect(repo.levels[i].number, i + 1);
    }
  });

  test('every level is well formed and solvable', () {
    for (final l in repo.levels) {
      final r = LevelValidator.validate(l);
      expect(r.errors, isEmpty, reason: 'level ${l.number}');
      expect(r.stuckSnakes, isEmpty, reason: 'level ${l.number}');
      expect(
        l.snakes.length,
        greaterThanOrEqualTo(2),
        reason: 'level ${l.number}',
      );
    }
  });

  test('every level can be played to completion through the engine', () {
    for (final l in repo.levels) {
      final engine = GameEngine(l);
      for (final id in LevelValidator.validate(l).solution) {
        expect(
          engine.tapSnake(id),
          isA<SnakeEscaped>(),
          reason: 'level ${l.number}',
        );
      }
      expect(engine.isComplete, isTrue, reason: 'level ${l.number}');
      expect(engine.state.mistakes, 0);
    }
  });

  test('playing hints alone always finishes a level (no dead ends)', () {
    for (final l in repo.levels) {
      final engine = GameEngine(l);
      var guard = 0;
      while (!engine.isComplete && guard++ < 500) {
        engine.tapSnake(engine.hint()!.id);
      }
      expect(engine.isComplete, isTrue, reason: 'level ${l.number}');
    }
  });

  test('layouts are all different', () {
    final seen = <String>{};
    for (final l in repo.levels) {
      final key = (l.toJson()..remove('n')).toString();
      expect(
        seen.add(key),
        isTrue,
        reason: 'level ${l.number} duplicates another',
      );
    }
  });

  test('difficulty bands and growth', () {
    expect(repo.level(1).difficulty, Difficulty.beginner);
    expect(repo.level(20).difficulty, Difficulty.beginner);
    expect(repo.level(21).difficulty, Difficulty.easy);
    expect(repo.level(41).difficulty, Difficulty.medium);
    expect(repo.level(61).difficulty, Difficulty.hard);
    expect(repo.level(81).difficulty, Difficulty.expert);
    expect(repo.level(100).difficulty, Difficulty.expert);
    double avg(int from) =>
        [for (var i = from; i < from + 20; i++) repo.level(i).snakes.length]
            .reduce((a, b) => a + b) /
        20;
    expect(avg(81), greaterThan(avg(1)));
    expect(avg(61), greaterThan(avg(21)));
  });

  test('the asset matches the generator (levels are reproducible)', () {
    for (final n in [1, 2, 3, 37, 64, 100]) {
      expect(
        LevelGenerator.build(n).toJson().toString(),
        repo.level(n).toJson().toString(),
        reason: 'level $n',
      );
    }
  });
}
