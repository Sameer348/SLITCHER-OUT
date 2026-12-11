import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../game/game_controller.dart';
import '../game/rendering/game_board.dart';
import '../models/level_model.dart';
import '../services/app_services.dart';
import '../services/sound_service.dart';
import '../widgets/animated_background.dart';
import '../widgets/custom_button.dart';
import 'level_complete_screen.dart';
import 'pause_overlay.dart';

/// Plays one level; moves on to the next level in place after a win.
class GameplayScreen extends StatefulWidget {
  const GameplayScreen({super.key, required this.levelNumber});

  final int levelNumber;

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen> {
  late AppServices _services;
  GameController? _controller;
  late int _level;
  bool _paused = false;
  bool _complete = false;
  int _attempt = 0; // forces a fresh board widget on restart/next

  @override
  void initState() {
    super.initState();
    _level = widget.levelNumber;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _services = AppScope.of(context);
    _controller ??= _createController(_level);
  }

  GameController _createController(int number) {
    final c = GameController(
      level: _services.levels.level(number),
      sound: _services.sound,
      haptics: _services.haptics,
    );
    c.onWin = _onWin;
    _services.storage.setLastPlayed(number);
    return c;
  }

  GameController get _c => _controller!;

  Future<void> _onWin() async {
    final c = _c;
    await _services.storage.completeLevel(c.level.number, c.stars);
    _services.sound.play(Sfx.success);
    _services.haptics.heavy();
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted || c != _controller) return;
    setState(() => _complete = true);
  }

  void _loadLevel(int number) {
    final old = _controller;
    setState(() {
      _level = number;
      _controller = _createController(number);
      _complete = false;
      _paused = false;
      _attempt++;
    });
    old?.dispose();
  }

  void _restart() {
    _c.restart();
    _c.paused = false;
    setState(() {
      _paused = false;
      _complete = false;
    });
  }

  void _setPaused(bool v) {
    _services.sound.play(Sfx.tap);
    _c.paused = v;
    setState(() => _paused = v);
  }

  void _goHome() {
    _services.sound.play(Sfx.tap);
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final level = _c.level;
    final hasNext = level.number < _services.levels.count;
    return PopScope(
      canPop: !_paused,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _paused) _setPaused(false);
      },
      child: Scaffold(
        body: AnimatedBackground(
          animate: false,
          child: Stack(
            children: [
              SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppConstants.maxContentWidth + 160,
                    ),
                    child: ListenableBuilder(
                      listenable: _c,
                      builder: (context, _) => Column(
                        children: [
                          _TopBar(
                            level: level,
                            onPause: () => _setPaused(true),
                            onRestart: _restart,
                          ),
                          _ProgressStrip(controller: _c),
                          if (level.number <= 3)
                            _TutorialTip(level: level.number),
                          Expanded(
                            child: GameBoard(
                              key: ValueKey('board-$_attempt'),
                              controller: _c,
                            ),
                          ),
                          _BoosterBar(controller: _c),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (_paused)
                PauseOverlay(
                  onResume: () => _setPaused(false),
                  onRestart: _restart,
                  onHome: _goHome,
                ),
              if (_complete)
                LevelCompleteOverlay(
                  key: ValueKey('complete-$_level-$_attempt'),
                  level: level.number,
                  stars: _c.stars,
                  moves: _c.moves,
                  mistakes: _c.mistakes,
                  hasNext: hasNext,
                  onNext: () {
                    _services.sound.play(Sfx.tap);
                    _loadLevel(level.number + 1);
                  },
                  onReplay: () {
                    _services.sound.play(Sfx.tap);
                    _loadLevel(level.number);
                  },
                  onHome: _goHome,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.level,
    required this.onPause,
    required this.onRestart,
  });

  final LevelModel level;
  final VoidCallback onPause;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final storage = services.storage;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
      child: Row(
        children: [
          RoundIconButton(
            icon: Icons.pause_rounded,
            tooltip: 'Pause',
            onPressed: onPause,
          ),
          const SizedBox(width: 8),
          ListenableBuilder(
            listenable: storage,
            builder: (_, _) => RoundIconButton(
              icon: storage.soundOn
                  ? Icons.volume_up_rounded
                  : Icons.volume_off_rounded,
              tooltip: storage.soundOn ? 'Mute sound' : 'Unmute sound',
              onPressed: () {
                storage.setSound(!storage.soundOn);
                services.sound.play(Sfx.tap);
              },
            ),
          ),
          Expanded(
            child: Column(
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Level ${level.number}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.snake(level.difficulty.index * 2)
                        .withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    level.difficulty.label.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 56), // balances the two left buttons
          RoundIconButton(
            icon: Icons.refresh_rounded,
            tooltip: 'Restart level',
            onPressed: onRestart,
          ),
        ],
      ),
    );
  }
}

class _ProgressStrip extends StatelessWidget {
  const _ProgressStrip({required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final freed = controller.total - controller.remaining;
    final fraction = controller.total == 0 ? 0.0 : freed / controller.total;
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
      child: Row(
        children: [
          const Icon(Icons.gesture_rounded, size: 18, color: Colors.white70),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: fraction),
                duration: const Duration(milliseconds: 300),
                builder: (_, v, _) => LinearProgressIndicator(
                  value: v,
                  minHeight: 9,
                  backgroundColor: Colors.white12,
                  valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '$freed/${controller.total}',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
          ),
          const SizedBox(width: 12),
          Row(
            children: [
              for (var i = 0; i < 3; i++)
                Icon(
                  Icons.star_rounded,
                  size: 18,
                  color: i < controller.stars
                      ? AppColors.star
                      : Colors.white.withValues(alpha: 0.2),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TutorialTip extends StatelessWidget {
  const _TutorialTip({required this.level});

  final int level;

  @override
  Widget build(BuildContext context) {
    final text = switch (level) {
      1 => 'Tap a snake to send it out the way its head points.',
      2 => 'Blocked snakes bump back. Free the front ones first!',
      _ => 'Tip: press and hold a snake to preview its route.',
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 10, 22, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.22),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.lightbulb_rounded,
              color: AppColors.accent,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BoosterBar extends StatelessWidget {
  const _BoosterBar({required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
      child: Column(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: c.visionArmed
                ? const Padding(
                    key: ValueKey('armed'),
                    padding: EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Tap a snake to see its route',
                      style: TextStyle(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  )
                : const SizedBox(key: ValueKey('idle'), height: 0),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Expanded(
                child: _Booster(
                  icon: Icons.undo_rounded,
                  label: 'Undo',
                  onPressed: c.canUndo ? c.undo : null,
                ),
              ),
              Expanded(
                child: _Booster(
                  icon: Icons.lightbulb_rounded,
                  label: 'Hint',
                  onPressed: c.won ? null : c.hint,
                ),
              ),
              Expanded(
                child: _Booster(
                  icon: Icons.visibility_rounded,
                  label: 'Path Vision',
                  active: c.visionArmed,
                  onPressed: c.won ? null : c.armVision,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Booster extends StatelessWidget {
  const _Booster({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool active;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      RoundIconButton(
        icon: icon,
        tooltip: label,
        onPressed: onPressed,
        size: 58,
        active: active,
      ),
      const SizedBox(height: 5),
      Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: onPressed == null ? Colors.white38 : Colors.white70,
        ),
      ),
    ],
  );
}
