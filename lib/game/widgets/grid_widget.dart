import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Geometry of the board inside the space it is given.
class BoardLayout {
  BoardLayout(Size size, this.columns, this.rows, {double padding = 10})
    : cell = _cellFor(size, columns, rows, padding) {
    final w = cell * columns, h = cell * rows;
    origin = Offset((size.width - w) / 2, (size.height - h) / 2);
  }

  final int columns;
  final int rows;
  final double cell;
  late final Offset origin;

  static double _cellFor(Size s, int c, int r, double pad) {
    final byW = (s.width - pad * 2) / c;
    final byH = (s.height - pad * 2) / r;
    return (byW < byH ? byW : byH).clamp(8.0, 110.0);
  }

  Rect get rect => origin & Size(cell * columns, cell * rows);

  /// Cell coordinates (fractional) for a local position.
  Offset toCells(Offset local) => (local - origin) / cell;

  Offset cellCenter(int x, int y) =>
      origin + Offset((x + 0.5) * cell, (y + 0.5) * cell);
}

/// Paints the board surface: a soft raised tray with a dotted grid.
class GridLayer {
  GridLayer._();

  static final Paint _p = Paint()..isAntiAlias = true;

  static void paint(Canvas canvas, BoardLayout layout) {
    final rect = layout.rect.inflate(layout.cell * 0.18);
    final radius = Radius.circular(layout.cell * 0.55);
    final rrect = RRect.fromRectAndRadius(rect, radius);

    // Drop shadow.
    _p
      ..shader = null
      ..color = AppColors.boardShadow
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, layout.cell * 0.35);
    canvas.drawRRect(rrect.shift(Offset(0, layout.cell * 0.22)), _p);
    _p.maskFilter = null;

    // Raised edge then the surface.
    _p.color = AppColors.boardEdge;
    canvas.drawRRect(rrect.shift(Offset(0, layout.cell * 0.08)), _p);
    _p.shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFFFFFAF0), AppColors.board],
    ).createShader(rect);
    canvas.drawRRect(rrect, _p);
    _p.shader = null;

    // Dots mark every cell centre.
    _p.color = AppColors.boardDot;
    final dot = layout.cell * 0.075;
    for (var y = 0; y < layout.rows; y++) {
      for (var x = 0; x < layout.columns; x++) {
        canvas.drawCircle(layout.cellCenter(x, y), dot, _p);
      }
    }
  }
}

/// A static board preview (used by level cards and menus).
class GridWidget extends StatelessWidget {
  const GridWidget({super.key, required this.columns, required this.rows});

  final int columns;
  final int rows;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _GridOnlyPainter(columns, rows),
    size: Size.infinite,
  );
}

class _GridOnlyPainter extends CustomPainter {
  _GridOnlyPainter(this.columns, this.rows);

  final int columns;
  final int rows;

  @override
  void paint(Canvas canvas, Size size) =>
      GridLayer.paint(canvas, BoardLayout(size, columns, rows));

  @override
  bool shouldRepaint(_GridOnlyPainter old) =>
      old.columns != columns || old.rows != rows;
}
