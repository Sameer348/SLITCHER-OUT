// Renders the original app icon and launch-screen emblem with the game's
// own snake painter, so every image in the app is drawn in code.
//
// Run: flutter test tool/render_assets_test.dart
// Output: build/brand/icon_1024.png, build/brand/launch_{1,2,3}x.png
// (tool/make_icons.py then resizes them into the Xcode asset catalogs).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:slither_out/core/constants/app_colors.dart';
import 'package:slither_out/game/rendering/snake_painter.dart';
import 'package:slither_out/game/rendering/snake_track.dart';
import 'package:slither_out/game/widgets/obstacle_widget.dart';

List<Offset> _pts(List<List<double>> xy) => [
  for (final p in xy) Offset(p[0], p[1]),
];

void _scene(Canvas canvas, double size, {required bool background}) {
  final cell = size / 6;
  if (background) {
    final rect = Rect.fromLTWH(0, 0, size, size);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF17818A), AppColors.bgBottom],
        ).createShader(rect),
    );
    // Board tray.
    final board = RRect.fromRectAndRadius(
      Rect.fromLTWH(cell * 0.55, cell * 0.7, cell * 4.9, cell * 4.75),
      Radius.circular(cell * 0.7),
    );
    canvas.drawRRect(
      board.shift(Offset(0, cell * 0.12)),
      Paint()..color = AppColors.boardEdge,
    );
    canvas.drawRRect(board, Paint()..color = AppColors.board);
    final dot = Paint()..color = AppColors.boardDot;
    for (var y = 1; y < 5; y++) {
      for (var x = 1; x < 5; x++) {
        canvas.drawCircle(
          Offset((x + 0.5) * cell, (y + 0.5) * cell),
          cell * 0.08,
          dot,
        );
      }
    }
    ObstaclePainter.paint(canvas, Offset(3.5 * cell, 3.5 * cell), cell);
  }
  final green = SnakeTrack.custom(
    _pts([
      [1.5, 4.5],
      [2.5, 4.5],
      [3.5, 4.5],
      [4.5, 4.5],
      [4.5, 3.5],
      [4.5, 2.5],
      [3.5, 2.5],
      [2.5, 2.5],
      [1.5, 2.5],
      [1.5, 1.5],
      [1.5, 0.5],
      [1.5, -0.5],
    ]),
    10,
  );
  final orange = SnakeTrack.custom(
    _pts([
      [2.5, 1.5],
      [3.5, 1.5],
      [4.5, 1.5],
      [5.5, 1.5],
    ]),
    3,
  );
  canvas.saveLayer(null, Paint()..color = const Color(0x40000000));
  SnakePainter.paintShadow(canvas, green, 0.3, cell, Offset.zero);
  SnakePainter.paintShadow(canvas, orange, 0, cell, Offset.zero);
  canvas.restore();
  SnakePainter.paint(
    canvas,
    track: orange,
    offset: 0,
    cell: cell,
    origin: Offset.zero,
    color: AppColors.snakes[1],
  );
  SnakePainter.paint(
    canvas,
    track: green,
    offset: 0.3,
    cell: cell,
    origin: Offset.zero,
    color: AppColors.snakes[0],
  );
}

Future<void> _save(int size, String path, {required bool background}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  _scene(canvas, size.toDouble(), background: background);
  final image = await recorder.endRecording().toImage(size, size);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  testWidgets('render brand assets', (tester) async {
    await tester.runAsync(() async {
      await _save(1024, 'build/brand/icon_1024.png', background: true);
      for (final s in [1, 2, 3]) {
        await _save(170 * s, 'build/brand/launch_${s}x.png', background: false);
      }
    });
  });
}
