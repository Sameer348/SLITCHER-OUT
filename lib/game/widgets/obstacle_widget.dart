import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Paints a rounded stone block that snakes cannot pass.
class ObstaclePainter {
  ObstaclePainter._();

  static final Paint _p = Paint()..isAntiAlias = true;

  static void paint(Canvas canvas, Offset center, double cell) {
    final size = cell * 0.86;
    final rect = Rect.fromCenter(center: center, width: size, height: size);
    final radius = Radius.circular(cell * 0.24);
    _p
      ..shader = null
      ..color = const Color(0x40000000);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.shift(Offset(0, cell * 0.08)), radius),
      _p,
    );
    _p.color = AppColors.stoneDark;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.shift(Offset(0, cell * 0.04)), radius),
      _p,
    );
    _p.shader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFB9C1CB), AppColors.stoneLight, Color(0xFF7A838F)],
    ).createShader(rect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(cell * 0.03), radius),
      _p,
    );
    _p.shader = null;
    // Cracks and a highlight give it a carved-stone feel.
    _p.color = const Color(0x55FFFFFF);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          rect.left + cell * 0.14,
          rect.top + cell * 0.1,
          size * 0.45,
          cell * 0.1,
        ),
        Radius.circular(cell * 0.05),
      ),
      _p,
    );
    // A few pebble speckles give it a carved-stone feel.
    final speck = Paint()..color = const Color(0x40485059);
    for (final o in const [
      Offset(0.14, 0.12),
      Offset(-0.16, 0.18),
      Offset(0.02, -0.04),
    ]) {
      canvas.drawCircle(center + o * cell, cell * 0.045, speck);
    }
  }
}

/// A single stone, e.g. for the how-to-play legend.
class ObstacleTile extends StatelessWidget {
  const ObstacleTile({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _TilePainter()),
  );
}

class _TilePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) => ObstaclePainter.paint(
    canvas,
    size.center(Offset.zero),
    size.shortestSide,
  );

  @override
  bool shouldRepaint(_TilePainter oldDelegate) => false;
}
