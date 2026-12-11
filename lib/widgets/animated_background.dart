import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

/// Deep jungle gradient with slowly drifting glows and leaves.
class AnimatedBackground extends StatefulWidget {
  const AnimatedBackground({
    super.key,
    required this.child,
    this.animate = true,
  });

  final Widget child;
  final bool animate;

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(child: CustomPaint(painter: _BgPainter(_c))),
        widget.child,
      ],
    );
  }
}

class _BgPainter extends CustomPainter {
  _BgPainter(this.anim) : super(repaint: anim);

  final Animation<double> anim;
  static final _leaves = List.generate(14, (i) {
    final r = math.Random(i * 31 + 7);
    return (
      r.nextDouble(),
      r.nextDouble(),
      0.6 + r.nextDouble() * 0.9,
      r.nextDouble() * math.pi * 2,
    );
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.bgTop, AppColors.bgBottom],
        ).createShader(rect),
    );

    final t = anim.value * 2 * math.pi;
    void glow(Offset c, double r, Color color) {
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = RadialGradient(colors: [color, color.withValues(alpha: 0)])
              .createShader(Rect.fromCircle(center: c, radius: r)),
      );
    }

    glow(
      Offset(size.width * (0.2 + 0.08 * math.sin(t)), size.height * 0.18),
      size.width * 0.7,
      AppColors.bgGlow.withValues(alpha: 0.32),
    );
    glow(
      Offset(
        size.width * (0.85 + 0.06 * math.cos(t)),
        size.height * (0.75 + 0.04 * math.sin(t)),
      ),
      size.width * 0.6,
      const Color(0xFF2A7FD4).withValues(alpha: 0.18),
    );

    // Drifting leaf silhouettes.
    final leaf = Paint()..color = const Color(0x14FFFFFF);
    for (final (x, y, s, phase) in _leaves) {
      final px = size.width * x + math.sin(t + phase) * 14;
      final py =
          (size.height * y + anim.value * size.height * 0.25 * s) %
              (size.height + 40) -
          20;
      final len = 18.0 * s;
      canvas.save();
      canvas.translate(px, py);
      canvas.rotate(phase + math.sin(t * 2 + phase) * 0.4);
      canvas.drawPath(
        Path()
          ..moveTo(0, -len)
          ..quadraticBezierTo(len * 0.6, 0, 0, len)
          ..quadraticBezierTo(-len * 0.6, 0, 0, -len),
        leaf,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_BgPainter old) => false;
}
