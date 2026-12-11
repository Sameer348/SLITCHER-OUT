import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../core/constants/app_colors.dart';
import '../../models/level_model.dart';
import '../game_controller.dart';
import '../widgets/grid_widget.dart';
import '../widgets/obstacle_widget.dart';
import 'board_animator.dart';
import 'snake_painter.dart';

/// The interactive puzzle board.
///
/// Repaints only while something moves: a [Ticker] runs while the
/// animator reports activity and stops as soon as the board is still.
class GameBoard extends StatefulWidget {
  const GameBoard({super.key, required this.controller});

  final GameController controller;

  @override
  State<GameBoard> createState() => _GameBoardState();
}

class _GameBoardState extends State<GameBoard>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  BoardLayout? _layout;

  BoardAnimator get _animator => widget.controller.animator;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    _animator.addListener(_maybeStart);
  }

  @override
  void didUpdateWidget(GameBoard old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.animator.removeListener(_maybeStart);
      _animator.addListener(_maybeStart);
    }
  }

  /// Board time carried across ticker restarts so it never jumps.
  double _base = 0;
  double _last = 0;

  void _maybeStart() {
    if (_animator.isAnimating && !_ticker.isActive) {
      _base = _last;
      _ticker.start();
    }
  }

  void _onTick(Duration elapsed) {
    _last = _base + elapsed.inMicroseconds / 1e6;
    _animator.tick(_last);
    if (!_animator.isAnimating) _ticker.stop();
  }

  @override
  void dispose() {
    _animator.removeListener(_maybeStart);
    _ticker.dispose();
    super.dispose();
  }

  void _onTapUp(TapUpDetails d) {
    final layout = _layout;
    if (layout == null) return;
    final c = layout.toCells(d.localPosition);
    widget.controller.tapAt(c.dx, c.dy);
  }

  void _onLongPress(LongPressStartDetails d) {
    final layout = _layout;
    if (layout == null) return;
    final c = layout.toCells(d.localPosition);
    final id = widget.controller.snakeNear(c.dx, c.dy);
    if (id != null) widget.controller.showPath(id);
  }

  @override
  Widget build(BuildContext context) {
    final level = widget.controller.level;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        _layout = BoardLayout(size, level.width, level.height, padding: 22);
        return Semantics(
          label: 'Puzzle board, ${widget.controller.remaining} snakes left',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: _onTapUp,
            onLongPressStart: _onLongPress,
            child: RepaintBoundary(
              child: CustomPaint(
                size: size,
                painter: BoardPainter(
                  animator: _animator,
                  level: level,
                  layout: _layout!,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Paints the board, stones, route overlays, snakes and particles.
class BoardPainter extends CustomPainter {
  BoardPainter({
    required this.animator,
    required this.level,
    required this.layout,
  }) : super(repaint: animator);

  final BoardAnimator animator;
  final LevelModel level;
  final BoardLayout layout;

  static final Paint _p = Paint()..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final cell = layout.cell;
    final origin = layout.origin;

    GridLayer.paint(canvas, layout);
    for (final w in level.walls) {
      ObstaclePainter.paint(canvas, layout.cellCenter(w.x, w.y), cell);
    }

    final vision = animator.vision;
    if (vision != null) _paintVision(canvas, vision);

    final visible = [
      for (final v in animator.visuals.values)
        if (!v.gone) v,
    ];
    // Moving snakes are drawn last so they pass over resting ones.
    visible.sort((a, b) {
      final am = a.offset != 0 ? 1 : 0, bm = b.offset != 0 ? 1 : 0;
      return am.compareTo(bm);
    });

    // All shadows in one translucent layer so overlaps stay even.
    canvas.saveLayer(
      Offset.zero & size,
      Paint()..color = const Color(0x2E000000),
    );
    for (final v in visible) {
      if (v.opacity >= 0.99) {
        SnakePainter.paintShadow(canvas, v.track, v.offset, cell, origin);
      }
    }
    canvas.restore();

    final hint = animator.hintSnake;
    for (final v in visible) {
      final color = AppColors.snake(v.snake.colorIndex);
      final fading = v.opacity < 0.99;
      if (v.snake.id == hint) {
        canvas.saveLayer(
          Offset.zero & size,
          Paint()
            ..color = Color.fromRGBO(255, 255, 255, 0.9 * animator.hintGlow()),
        );
        SnakePainter.paintGlow(
          canvas,
          v.track,
          v.offset,
          cell,
          origin,
          const Color(0xFFFFB21E),
        );
        canvas.restore();
      }
      if (fading) {
        canvas.saveLayer(
          Offset.zero & size,
          Paint()..color = Color.fromRGBO(0, 0, 0, v.opacity),
        );
      }
      SnakePainter.paint(
        canvas,
        track: v.track,
        offset: v.offset,
        cell: cell,
        origin: origin,
        color: color,
        flash: v.flash,
      );
      if (fading) canvas.restore();
    }

    if (vision != null) _paintVisionMarker(canvas, vision);

    for (final p in animator.particles) {
      _p.color = p.color.withValues(alpha: p.fade);
      canvas.drawCircle(
        origin + p.position * cell,
        cell * p.size * (0.5 + p.fade * 0.5),
        _p,
      );
    }
  }

  void _paintVision(Canvas canvas, VisionOverlay vision) {
    final check = vision.check;
    final cell = layout.cell;
    final clear = check.isClear;
    final color = clear ? const Color(0xFF2FBF71) : const Color(0xFFF2483F);
    final fade = vision.fadeAt(animator.now);
    _p.color = color.withValues(alpha: 0.22 * fade);
    final cells = clear ? check.route : check.route.take(check.freeCells + 1);
    for (final c in cells) {
      final r = Rect.fromCenter(
        center: layout.cellCenter(c.x, c.y),
        width: cell * 0.9,
        height: cell * 0.9,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, Radius.circular(cell * 0.2)),
        _p,
      );
    }
    // Chevrons pointing the way out.
    final dir = animator.visuals[vision.snakeId]?.track.direction;
    if (dir == null) return;
    final chevron = Paint()
      ..color = color.withValues(alpha: 0.85 * fade)
      ..style = PaintingStyle.stroke
      ..strokeWidth = cell * 0.09
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final f = Offset(dir.dx.toDouble(), dir.dy.toDouble());
    final s = Offset(-f.dy, f.dx);
    for (final c in check.route.take(check.freeCells)) {
      final m = layout.cellCenter(c.x, c.y);
      final tip = m + f * (cell * 0.14);
      canvas.drawPath(
        Path()
          ..moveTo(
            (tip - f * (cell * 0.2) + s * (cell * 0.18)).dx,
            (tip - f * (cell * 0.2) + s * (cell * 0.18)).dy,
          )
          ..lineTo(tip.dx, tip.dy)
          ..lineTo(
            (tip - f * (cell * 0.2) - s * (cell * 0.18)).dx,
            (tip - f * (cell * 0.2) - s * (cell * 0.18)).dy,
          ),
        chevron,
      );
    }
  }

  void _paintVisionMarker(Canvas canvas, VisionOverlay vision) {
    final at = vision.check.blockedAt;
    if (at == null) return;
    final cell = layout.cell;
    final fade = vision.fadeAt(animator.now);
    final c = layout.cellCenter(at.x, at.y);
    final ring = Paint()
      ..color = const Color(0xFFF2483F).withValues(alpha: fade)
      ..style = PaintingStyle.stroke
      ..strokeWidth = cell * 0.08;
    canvas.drawCircle(c, cell * 0.42, ring);
    final d = cell * 0.16;
    canvas.drawLine(c + Offset(-d, -d), c + Offset(d, d), ring);
    canvas.drawLine(c + Offset(d, -d), c + Offset(-d, d), ring);
  }

  @override
  bool shouldRepaint(BoardPainter old) =>
      old.animator != animator ||
      old.level != level ||
      old.layout.cell != layout.cell ||
      old.layout.origin != layout.origin;
}
