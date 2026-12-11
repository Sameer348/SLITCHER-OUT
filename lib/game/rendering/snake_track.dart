import 'dart:ui';

import '../../models/snake_model.dart';
import '../engine/path_validator.dart';

/// The polyline a snake slides along, in board cell units.
///
/// Points are cell centres from the tail, through the body, to the head,
/// then on straight ahead past the board edge. A snake drawn at [offset]
/// covers track positions offset … offset + length − 1, so moving the snake
/// is just a change of one number and the body always follows the head's
/// exact path.
class SnakeTrack {
  SnakeTrack._(this.points, this.length, this.routeLength, this.direction);

  factory SnakeTrack.forSnake(SnakeModel snake, int width, int height) {
    final route = PathValidator.escapeRoute(snake, width, height);
    final pts = <Offset>[
      for (final c in snake.cells.reversed) Offset(c.x + 0.5, c.y + 0.5),
    ];
    final extra = route.length + snake.length + 3;
    var p = snake.head;
    for (var i = 0; i < extra; i++) {
      p = p.step(snake.direction);
      pts.add(Offset(p.x + 0.5, p.y + 0.5));
    }
    return SnakeTrack._(pts, snake.length, route.length, snake.direction);
  }

  /// A free-form track (for decorative snakes on menus). [points] run from
  /// tail to head and beyond, one cell unit apart.
  factory SnakeTrack.custom(List<Offset> points, int length) =>
      SnakeTrack._(points, length, 0, Direction.right);

  final List<Offset> points;
  final int length;

  /// Free cells between the head and the board edge in an empty board.
  final int routeLength;
  final Direction direction;

  /// Offset at which the head centre crosses the board edge.
  double get edgeOffset => routeLength + 0.5;

  /// Offset at which the whole snake, tail included, is off the board.
  double get exitOffset => routeLength + length + 0.7;

  Offset pointAt(double s) {
    if (s <= 0) return points.first;
    final last = points.length - 1;
    if (s >= last) return points[last];
    final i = s.floor();
    final f = s - i;
    return Offset.lerp(points[i], points[i + 1], f)!;
  }

  /// Head position for a snake drawn at [offset].
  Offset headAt(double offset) => pointAt(offset + length - 1);

  /// Unit vector the head is travelling along.
  Offset headingAt(double offset) {
    final h = offset + length - 1;
    final a = pointAt(h - 0.35), b = pointAt(h + 0.05);
    final d = b - a;
    final len = d.distance;
    return len < 1e-6
        ? Offset(direction.dx.toDouble(), direction.dy.toDouble())
        : d / len;
  }
}
