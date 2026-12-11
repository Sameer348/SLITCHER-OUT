import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../models/level_model.dart';
import '../../models/snake_model.dart';
import '../engine/path_validator.dart';
import 'snake_track.dart';

/// Per-snake drawing state.
class SnakeVisual {
  SnakeVisual(this.snake, this.track);

  final SnakeModel snake;
  final SnakeTrack track;

  /// Position along the track (0 = resting in place).
  double offset = 0;

  /// True once the snake has fully left the board.
  bool gone = false;

  /// Red "ouch" tint, 0–1.
  double flash = 0;
  double _flashUntil = 0;

  /// Fade while crossing the board edge, 0–1.
  double get opacity {
    if (offset <= track.edgeOffset) return 1;
    final span = track.exitOffset - track.edgeOffset;
    final t = (offset - track.edgeOffset) / span;
    return (1 - t * t).clamp(0.0, 1.0);
  }
}

/// A short-lived sparkle in board cell units.
class Particle {
  Particle(this.position, this.velocity, this.color, this.size, this.life);

  Offset position;
  Offset velocity;
  final Color color;
  final double size;
  final double life;
  double age = 0;

  double get fade => (1 - age / life).clamp(0.0, 1.0);
}

enum _Kind { escape, bump, enter }

class _Anim {
  _Anim(this.kind, this.duration, this.distance, {this.from = 0, this.blocker});

  final _Kind kind;
  double? start; // set on the first tick
  final double duration;
  final double distance;
  final double from;
  final int? blocker;
  bool impactDone = false;
}

/// Route overlay shown by the Path Vision booster.
class VisionOverlay {
  VisionOverlay(this.snakeId, this.check, this.duration);

  final int snakeId;
  final PathCheck check;
  final double duration;
  double? until; // set on the first tick

  /// 1 while showing, fading to 0 over the last 0.4 s.
  double fadeAt(double now) {
    final u = until;
    return u == null ? 1 : ((u - now) / 0.4).clamp(0.0, 1.0);
  }
}

/// Drives every animation on the board from a monotonic clock.
///
/// The puzzle logic updates instantly; this class only decides where
/// things are drawn. The board widget calls [tick] once per frame while
/// [isAnimating] is true and stops its ticker when the board is still, so
/// an idle board uses no CPU.
class BoardAnimator extends ChangeNotifier {
  BoardAnimator(LevelModel level) {
    reset(level);
  }
  final Map<int, SnakeVisual> visuals = {};
  final Map<int, _Anim> _anims = {};
  final List<Particle> particles = [];
  final math.Random _rng = math.Random();

  int? hintSnake;
  double? _hintUntil;
  VisionOverlay? vision;
  double now = 0;

  /// Called when a bumping snake hits its obstacle (for sound/haptics).
  void Function(int snakeId)? onImpact;

  /// Called when an escaping snake's head crosses the board edge.
  void Function(int snakeId)? onExitEdge;

  /// Board time in seconds, advanced only by [tick]. Animations started
  /// between frames begin on the next tick, so idle time never counts.
  double get _t => now;

  void reset(LevelModel level) {
    visuals
      ..clear()
      ..addAll({
        for (final s in level.snakes)
          s.id: SnakeVisual(
            s,
            SnakeTrack.forSnake(s, level.width, level.height),
          ),
      });
    _anims.clear();
    particles.clear();
    hintSnake = null;
    vision = null;
    notifyListeners();
  }

  bool get isAnimating =>
      _anims.isNotEmpty ||
      particles.isNotEmpty ||
      hintSnake != null ||
      vision != null ||
      visuals.values.any((v) => v.flash > 0);

  /// Whether any snake is still sliding off the board.
  bool get hasEscapesRunning =>
      _anims.values.any((a) => a.kind == _Kind.escape);

  bool isBusy(int snakeId) => _anims.containsKey(snakeId);

  double hintGlow() {
    if (hintSnake == null) return 0;
    return 0.55 + 0.45 * math.sin(now * 7);
  }

  void startEscape(int id) {
    final v = visuals[id];
    if (v == null) return;
    final d = v.track.exitOffset;
    _anims[id] = _Anim(_Kind.escape, 0.12 + d / AppConstants.escapeSpeed, d);
    if (hintSnake == id) hintSnake = null;
    if (vision?.snakeId == id) vision = null;
    notifyListeners();
  }

  void startBump(int id, int freeCells, int? blocker) {
    final v = visuals[id];
    if (v == null) return;
    final d = freeCells + 0.3;
    _anims[id] = _Anim(
      _Kind.bump,
      2 * (0.07 + d / AppConstants.bumpSpeed),
      d,
      blocker: blocker,
    );
    notifyListeners();
  }

  /// Slides a snake back in from off-board (undo).
  void startEnter(int id) {
    final v = visuals[id];
    if (v == null) return;
    final from = v.gone ? v.track.exitOffset : v.offset;
    v.gone = false;
    _anims[id] = _Anim(
      _Kind.enter,
      0.12 + from / AppConstants.returnSpeed,
      0,
      from: from,
    );
    notifyListeners();
  }

  void showHint(int id) {
    hintSnake = id;
    _hintUntil = null;
    notifyListeners();
  }

  void showVision(int id, PathCheck check) {
    vision = VisionOverlay(
      id,
      check,
      AppConstants.pathVisionDuration.inMilliseconds / 1000,
    );
    notifyListeners();
  }

  void flash(int id) {
    final v = visuals[id];
    if (v == null) return;
    v._flashUntil = _t + 0.5;
    v.flash = 1;
  }

  /// Advances to [time] (seconds, monotonic).
  void tick(double time) {
    final t = time;
    final dt = (t - now).clamp(0.0, 0.05);
    now = t;

    final done = <int>[];
    _anims.forEach((id, a) {
      final v = visuals[id]!;
      final start = a.start ??= t;
      final u = ((t - start) / a.duration).clamp(0.0, 1.0);
      switch (a.kind) {
        case _Kind.escape:
          // Quick start, then accelerate away.
          v.offset = a.distance * (0.3 * u + 0.7 * u * u);
          if (!a.impactDone && v.offset >= v.track.edgeOffset) {
            a.impactDone = true;
            _burst(v);
            onExitEdge?.call(id);
          }
          if (u >= 1) {
            v.gone = true;
            done.add(id);
          }
        case _Kind.bump:
          v.offset = a.distance * math.sin(math.pi * u);
          if (!a.impactDone && u >= 0.5) {
            a.impactDone = true;
            flash(id);
            if (a.blocker != null) flash(a.blocker!);
            onImpact?.call(id);
          }
          if (u >= 1) {
            v.offset = 0;
            done.add(id);
          }
        case _Kind.enter:
          final e = 1 - u;
          v.offset = a.from * e * e;
          if (u >= 1) {
            v.offset = 0;
            done.add(id);
          }
      }
    });
    for (final id in done) {
      _anims.remove(id);
    }

    for (final v in visuals.values) {
      if (v.flash > 0) {
        v.flash = ((v._flashUntil - t) / 0.5).clamp(0.0, 1.0);
      }
    }

    for (final p in particles) {
      p.age += dt;
      p.position += p.velocity * dt;
      p.velocity = p.velocity * (1 - 2.2 * dt);
    }
    particles.removeWhere((p) => p.age >= p.life);

    if (hintSnake != null) {
      _hintUntil ??= t + AppConstants.hintDuration.inMilliseconds / 1000;
      if (t > _hintUntil!) hintSnake = null;
    }
    final vis = vision;
    if (vis != null) {
      vis.until ??= t + vis.duration;
      if (t > vis.until!) vision = null;
    }

    notifyListeners();
  }

  void _burst(SnakeVisual v) {
    final origin = v.track.headAt(v.track.edgeOffset);
    final dir = Offset(
      v.track.direction.dx.toDouble(),
      v.track.direction.dy.toDouble(),
    );
    final color = AppColors.snake(v.snake.colorIndex);
    for (var i = 0; i < 16; i++) {
      final spread = (_rng.nextDouble() - 0.5) * 2.2;
      final speed = 1.5 + _rng.nextDouble() * 3.5;
      final vel = Offset(
        dir.dx * speed + -dir.dy * spread * 2,
        dir.dy * speed + dir.dx * spread * 2,
      );
      particles.add(
        Particle(
          origin,
          vel,
          i.isEven ? color : const Color(0xFFFFF6C8),
          0.06 + _rng.nextDouble() * 0.09,
          0.45 + _rng.nextDouble() * 0.35,
        ),
      );
    }
  }
}
