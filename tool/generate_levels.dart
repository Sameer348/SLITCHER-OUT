// Generates assets/levels/levels.json: 100 validated levels.
//
// Run from the project root:  dart run tool/generate_levels.dart [count]
//
// Every level goes through LevelValidator; the script stops with an error
// if any level is malformed or cannot be cleared, so an impossible puzzle
// can never be written to the asset file.
import 'dart:convert';
import 'dart:io';

import 'package:slither_out/game/engine/level_generator.dart';
import 'package:slither_out/game/engine/level_validator.dart';

void main(List<String> args) {
  final count = args.isEmpty ? 100 : int.parse(args.first);
  final levels = <Map<String, dynamic>>[];
  for (var n = 1; n <= count; n++) {
    final level = LevelGenerator.build(n);
    final result = LevelValidator.validate(level);
    if (!result.isSolvable) {
      stderr.writeln(
        'Level $n failed validation: ${result.errors} '
        'stuck=${result.stuckSnakes}',
      );
      exit(1);
    }
    levels.add(level.toJson());
    stdout.writeln(
      'Level ${n.toString().padLeft(3)}: '
      '${level.width}x${level.height}  snakes=${level.snakes.length.toString().padLeft(2)}  '
      'walls=${level.walls.length}  depth=${result.depth}',
    );
  }
  final file = File('assets/levels/levels.json');
  file.writeAsStringSync(jsonEncode({'version': 1, 'levels': levels}));
  stdout.writeln(
    'Wrote ${levels.length} levels to ${file.path} '
    '(${file.lengthSync()} bytes)',
  );
}
