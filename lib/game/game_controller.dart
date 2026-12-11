import 'package:flutter/foundation.dart';

import '../models/level_model.dart';
import '../models/snake_model.dart';
import '../services/haptic_service.dart';
import '../services/sound_service.dart';
import 'engine/game_engine.dart';
import 'rendering/board_animator.dart';

/// Connects the pure [GameEngine] with animation, sound and haptics, and
/// exposes the actions the gameplay screen offers (tap, undo, restart,
/// hint, path vision).
class GameController extends ChangeNotifier {
  GameController({
    required this.level,
    required this.sound,
    required this.haptics,
  }) : engine = GameEngine(level),
       animator = BoardAnimator(level) {
    animator.onImpact = (_) {
      sound.play(Sfx.bump);
      haptics.medium();
    };
    animator.onExitEdge = (_) => haptics.light();
    animator.addListener(_checkWin);
  }

  final LevelModel level;
  final SoundService sound;
  final HapticService haptics;
  final GameEngine engine;
  final BoardAnimator animator;

  /// Set by the screen; fired once when the board is clear and the last
  /// snake has finished sliding away.
  VoidCallback? onWin;

  bool _won = false;
  bool get won => _won;

  /// When true, the next snake tap shows its route instead of moving it.
  bool visionArmed = false;

  bool paused = false;

  int get moves => engine.state.moves;
  int get mistakes => engine.state.mistakes;
  int get stars => engine.state.stars;
  int get remaining => engine.state.activeSnakes.length;
  int get total => engine.state.totalSnakes;
  bool get canUndo => engine.canUndo && !_won;

  void _checkWin() {
    if (_won || !engine.isComplete || animator.hasEscapesRunning) return;
    _won = true;
    notifyListeners();
    onWin?.call();
  }

  /// Handles a tap on a board cell (fractional cell coordinates).
  void tapAt(double cx, double cy) {
    final id = snakeNear(cx, cy);
    if (id != null) tapSnake(id);
  }

  /// The snake under or very close to a point, so slightly-off taps on
  /// thin snakes still register.
  int? snakeNear(double cx, double cy) {
    final cell = GridPos(cx.floor(), cy.floor());
    final direct = engine.snakeAt(cell);
    if (direct != null) return direct.id;
    int? best;
    var bestDist = 0.62 * 0.62;
    for (final s in engine.state.activeSnakes.values) {
      for (final c in s.cells) {
        final dx = c.x + 0.5 - cx, dy = c.y + 0.5 - cy;
        final d = dx * dx + dy * dy;
        if (d < bestDist) {
          bestDist = d;
          best = s.id;
        }
      }
    }
    return best;
  }

  void tapSnake(int id) {
    if (_won || paused || animator.isBusy(id)) return;
    if (visionArmed) {
      visionArmed = false;
      showPath(id);
      notifyListeners();
      return;
    }
    final result = engine.tapSnake(id);
    switch (result) {
      case null:
        return;
      case SnakeEscaped():
        animator.startEscape(id);
        sound.play(Sfx.slither);
        haptics.selection();
      case SnakeBlocked(:final check):
        animator.startBump(id, check.freeCells, check.blockingSnakeId);
        haptics.light();
    }
    notifyListeners();
  }

  /// Path Vision: highlight a snake's escape route for a few seconds.
  void showPath(int id) {
    final snake = engine.snakeById(id);
    if (snake == null) return;
    animator.showVision(id, engine.checkPath(snake));
    sound.play(Sfx.vision);
    haptics.selection();
  }

  void armVision() {
    if (_won) return;
    visionArmed = !visionArmed;
    sound.play(Sfx.tap);
    haptics.selection();
    notifyListeners();
  }

  /// Hint: glow a snake that can leave now.
  void hint() {
    if (_won) return;
    final s = engine.hint();
    if (s == null) return;
    animator.showHint(s.id);
    sound.play(Sfx.hint);
    haptics.selection();
    notifyListeners();
  }

  void undo() {
    if (!canUndo) return;
    final s = engine.undo();
    if (s == null) return;
    animator.startEnter(s.id);
    sound.play(Sfx.undo);
    haptics.light();
    notifyListeners();
  }

  void restart() {
    engine.restart();
    animator.reset(level);
    _won = false;
    visionArmed = false;
    sound.play(Sfx.tap);
    notifyListeners();
  }

  @override
  void dispose() {
    animator.removeListener(_checkWin);
    animator.dispose();
    super.dispose();
  }
}
