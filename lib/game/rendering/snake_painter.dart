import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/painting.dart';

import '../../core/utils/geometry.dart';
import 'snake_track.dart';

/// Draws glossy, rounded "3D" snakes along a [SnakeTrack].
///
/// The body is a chain of overlapping discs (dark rim, coloured body, soft
/// stripes, top highlight) that tapers toward the tail; the head is an oval
/// with eyes looking where the snake is heading. Everything is vector maths,
/// so snakes stay crisp on every screen size.
class SnakePainter {
  SnakePainter._();

  static final Paint _fill = Paint()..isAntiAlias = true;
  static final Paint _stroke = Paint()
    ..isAntiAlias = true
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  static const double _step = 0.13; // sample spacing in cells

  /// Body radius as a share of the cell size.
  static const double radiusFactor = 0.39;

  static double _radiusAt(double t) => 0.58 + 0.42 * smoothstep(t * 2.4);

  static Color _darken(Color c, double amount) =>
      Color.lerp(c, const Color(0xFF10202A), amount)!;

  static Color _lighten(Color c, double amount) =>
      Color.lerp(c, const Color(0xFFFFFFFF), amount)!;

  /// Iterates sample points from tail to head.
  static void _forSamples(
    SnakeTrack track,
    double offset,
    void Function(Offset p, double t, double bodyPos) f,
  ) {
    final span = math.max(1, track.length - 1).toDouble();
    final count = (span / _step).ceil();
    for (var i = 0; i <= count; i++) {
      final bodyPos = math.min(span, i * _step);
      f(track.pointAt(offset + bodyPos), bodyPos / span, bodyPos);
    }
  }

  /// Soft drop shadow (draw all shadows inside one translucent layer).
  static void paintShadow(
    Canvas canvas,
    SnakeTrack track,
    double offset,
    double cell,
    Offset origin,
  ) {
    final r = cell * radiusFactor;
    _fill.color = const Color(0xFF000000);
    final shift = Offset(r * 0.12, r * 0.38);
    _forSamples(track, offset, (p, t, _) {
      canvas.drawCircle(origin + p * cell + shift, r * _radiusAt(t), _fill);
    });
    canvas.drawCircle(
      origin + track.headAt(offset) * cell + shift,
      r * 1.08,
      _fill,
    );
  }

  /// Opaque halo around a snake; draw it inside a translucent layer.
  static void paintGlow(
    Canvas canvas,
    SnakeTrack track,
    double offset,
    double cell,
    Offset origin,
    Color color,
  ) {
    final r = cell * radiusFactor;
    _fill.color = color;
    _forSamples(track, offset, (p, t, _) {
      canvas.drawCircle(origin + p * cell, r * (_radiusAt(t) + 0.6), _fill);
    });
    canvas.drawCircle(origin + track.headAt(offset) * cell, r * 1.75, _fill);
  }

  static void paint(
    Canvas canvas, {
    required SnakeTrack track,
    required double offset,
    required double cell,
    required Offset origin,
    required Color color,
    double flash = 0,
  }) {
    final r = cell * radiusFactor;
    final base = flash > 0
        ? Color.lerp(color, const Color(0xFFFF2D2D), 0.65 * flash)!
        : color;
    final rim = _darken(base, 0.42);
    final stripe = _darken(base, 0.14);
    final shine = _lighten(base, 0.5);

    // Rim.
    _fill.color = rim;
    _forSamples(track, offset, (p, t, _) {
      canvas.drawCircle(origin + p * cell, r * _radiusAt(t), _fill);
    });
    // Body with gentle bands that move with the snake.
    _forSamples(track, offset, (p, t, bodyPos) {
      final band = 0.5 + 0.5 * math.cos(bodyPos * 2 * math.pi / 0.85);
      _fill.color = Color.lerp(base, stripe, band * 0.55)!;
      canvas.drawCircle(origin + p * cell, r * _radiusAt(t) * 0.8, _fill);
    });
    // Top highlight for the glossy look (light comes from above).
    // One smooth stroke (not discs) so the sheen has no beading.
    final lift = Offset(-r * 0.06, -r * 0.3);
    final sheen = Path();
    var started = false;
    _forSamples(track, offset, (p, t, _) {
      if (t < 0.12) return;
      final q = origin + p * cell + lift * _radiusAt(t);
      if (!started) {
        sheen.moveTo(q.dx, q.dy);
        started = true;
      } else {
        sheen.lineTo(q.dx, q.dy);
      }
    });
    _stroke
      ..color = shine.withValues(alpha: 0.75)
      ..strokeWidth = r * 0.46;
    canvas.drawPath(sheen, _stroke);

    final heading = track.headingAt(offset);
    _paintHead(
      canvas,
      origin + track.headAt(offset) * cell,
      heading.dx,
      heading.dy,
      r,
      base,
      rim,
      shine,
    );
  }

  static void _paintHead(
    Canvas canvas,
    Offset c,
    double dx,
    double dy,
    double r,
    Color base,
    Color rim,
    Color shine,
  ) {
    final angle = math.atan2(dy, dx);
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angle);
    // Head oval, nudged forward.
    final headRect = Rect.fromCenter(
      center: Offset(r * 0.12, 0),
      width: r * 2.35,
      height: r * 2.08,
    );
    _fill.color = rim;
    canvas.drawOval(headRect, _fill);
    _fill.color = base;
    canvas.drawOval(headRect.deflate(r * 0.17), _fill);
    canvas.restore();

    // Highlight stays on top regardless of rotation.
    _fill.color = shine;
    canvas.drawOval(
      Rect.fromCenter(
        center: c + Offset(-r * 0.12, -r * 0.42),
        width: r * 0.9,
        height: r * 0.42,
      ),
      _fill,
    );

    // Eyes: placed sideways of the travel direction.
    final fwd = Offset(dx, dy);
    final side = Offset(-dy, dx);
    for (final s in const [-1.0, 1.0]) {
      final eye = c + fwd * (r * 0.42) + side * (r * 0.5 * s);
      _fill.color = const Color(0xFFFFFFFF);
      canvas.drawCircle(eye, r * 0.34, _fill);
      _fill.color = const Color(0xFF15202B);
      canvas.drawCircle(eye + fwd * (r * 0.1), r * 0.19, _fill);
      _fill.color = const Color(0xFFFFFFFF);
      canvas.drawCircle(
        eye + fwd * (r * 0.14) + Offset(-r * 0.05, -r * 0.07),
        r * 0.065,
        _fill,
      );
    }
    // Rosy cheeks for a friendly face.
    _fill.color = const Color(0x55FF6F91);
    for (final s in const [-1.0, 1.0]) {
      canvas.drawCircle(
        c + fwd * (r * 0.05) + side * (r * 0.78 * s),
        r * 0.16,
        _fill,
      );
    }
  }
}
