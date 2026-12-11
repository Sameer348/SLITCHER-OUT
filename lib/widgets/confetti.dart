import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

/// A one-shot burst of confetti for celebrations.
class Confetti extends StatefulWidget {
  const Confetti({super.key, this.count = 90});

  final int count;

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  )..forward();
  late final List<_Piece> _pieces;

  @override
  void initState() {
    super.initState();
    final r = math.Random();
    _pieces = List.generate(widget.count, (i) {
      final angle = -math.pi / 2 + (r.nextDouble() - 0.5) * 1.9;
      final speed = 0.7 + r.nextDouble() * 0.9;
      return _Piece(
        vx: math.cos(angle) * speed * 0.55,
        vy: math.sin(angle) * speed * 1.2,
        color: AppColors.snakes[i % AppColors.snakes.length],
        size: 6 + r.nextDouble() * 7,
        spin: (r.nextDouble() - 0.5) * 14,
        delay: r.nextDouble() * 0.12,
      );
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(
        painter: _ConfettiPainter(_c, _pieces),
        size: Size.infinite,
      ),
    ),
  );
}

class _Piece {
  _Piece({
    required this.vx,
    required this.vy,
    required this.color,
    required this.size,
    required this.spin,
    required this.delay,
  });

  final double vx, vy, size, spin, delay;
  final Color color;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.anim, this.pieces) : super(repaint: anim);

  final Animation<double> anim;
  final List<_Piece> pieces;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final origin = Offset(size.width / 2, size.height * 0.42);
    for (final p in pieces) {
      final t = ((anim.value - p.delay) * 3.2).clamp(0.0, 3.2);
      if (t <= 0) continue;
      final x = origin.dx + p.vx * size.width * t;
      final y = origin.dy + (p.vy * t + 0.9 * t * t) * size.height * 0.35;
      final fade = (1 - anim.value).clamp(0.0, 1.0);
      paint.color = p.color.withValues(alpha: fade);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.spin * t);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size,
            height: p.size * 0.55,
          ),
          const Radius.circular(2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => false;
}
