import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../game/rendering/snake_painter.dart';
import '../game/rendering/snake_track.dart';

/// Shapes a decorative snake can follow.
enum SnakePathShape { circle, wave }

/// An endlessly slithering snake drawn with the same painter as the game,
/// used on the splash and home screens.
class DecorativeSnake extends StatefulWidget {
  const DecorativeSnake({
    super.key,
    required this.color,
    this.shape = SnakePathShape.wave,
    this.length = 7,
    this.speed = 2.2,
    this.cells = 10,
  });

  final Color color;
  final SnakePathShape shape;
  final int length;

  /// Cells per second.
  final double speed;

  /// How many cells fit across the widget (sets the snake's thickness).
  final double cells;

  @override
  State<DecorativeSnake> createState() => _DecorativeSnakeState();
}

class _DecorativeSnakeState extends State<DecorativeSnake>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 60),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(painter: _DecoPainter(widget, _c), size: Size.infinite),
  );
}

class _DecoPainter extends CustomPainter {
  _DecoPainter(this.w, this.anim) : super(repaint: anim);

  final DecorativeSnake w;
  final Animation<double> anim;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / w.cells;
    final t = anim.value * 60 * w.speed;
    switch (w.shape) {
      case SnakePathShape.circle:
        // Chases its own tail around a ring.
        final radius =
            (math.min(size.width, size.height) / 2 - cell * 0.6) / cell;
        final circumference = 2 * math.pi * radius;
        final n = circumference.floor();
        final pts = <Offset>[
          for (var i = 0; i <= n * 2 + w.length; i++)
            Offset(
                  math.cos(-math.pi / 2 + 2 * math.pi * i / n),
                  math.sin(-math.pi / 2 + 2 * math.pi * i / n),
                ) *
                radius,
        ];
        final track = SnakeTrack.custom(pts, w.length);
        final origin = size.center(Offset.zero);
        SnakePainter.paint(
          canvas,
          track: track,
          offset: t % n,
          cell: cell,
          origin: origin,
          color: w.color,
        );
      case SnakePathShape.wave:
        // Slides across, then re-enters from the left.
        final span = w.cells + w.length + 1.5;
        final rows = size.height / cell;
        final pts = <Offset>[
          for (var i = 0; i <= span + w.length + 2; i++)
            Offset(
              i - w.length - 1.0,
              rows / 2 + math.sin(i * 0.9) * (rows / 2 - 0.7),
            ),
        ];
        final track = SnakeTrack.custom(pts, w.length);
        SnakePainter.paint(
          canvas,
          track: track,
          offset: t % span,
          cell: cell,
          origin: Offset.zero,
          color: w.color,
        );
    }
  }

  @override
  bool shouldRepaint(_DecoPainter old) => old.w != w;
}
