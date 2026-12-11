import 'dart:math' as math;
import 'dart:ui';

/// Small maths helpers shared by painters.
double clamp01(double v) => v < 0 ? 0 : (v > 1 ? 1 : v);

double smoothstep(double v) {
  final t = clamp01(v);
  return t * t * (3 - 2 * t);
}

Offset rotate(Offset v, double angle) {
  final c = math.cos(angle), s = math.sin(angle);
  return Offset(v.dx * c - v.dy * s, v.dx * s + v.dy * c);
}
