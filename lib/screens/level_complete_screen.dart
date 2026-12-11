import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../services/app_services.dart';
import '../services/sound_service.dart';
import '../widgets/confetti.dart';
import '../widgets/custom_button.dart';

/// Celebration card shown over the board when a level is cleared.
class LevelCompleteOverlay extends StatefulWidget {
  const LevelCompleteOverlay({
    super.key,
    required this.level,
    required this.stars,
    required this.moves,
    required this.mistakes,
    required this.hasNext,
    required this.onNext,
    required this.onReplay,
    required this.onHome,
  });

  final int level;
  final int stars;
  final int moves;
  final int mistakes;
  final bool hasNext;
  final VoidCallback onNext;
  final VoidCallback onReplay;
  final VoidCallback onHome;

  @override
  State<LevelCompleteOverlay> createState() => _LevelCompleteOverlayState();
}

class _LevelCompleteOverlayState extends State<LevelCompleteOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  final List<bool> _starPlayed = [false, false, false];

  @override
  void initState() {
    super.initState();
    _c.addListener(_starSounds);
    _c.forward();
  }

  void _starSounds() {
    final services = AppScope.of(context);
    for (var i = 0; i < widget.stars; i++) {
      if (!_starPlayed[i] && _c.value >= 0.35 + i * 0.17) {
        _starPlayed[i] = true;
        services.sound.play(Sfx.star);
        services.haptics.light();
      }
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  String get _message => switch (widget.stars) {
    3 => 'Flawless!',
    2 => 'Great job!',
    _ => 'Level cleared!',
  };

  @override
  Widget build(BuildContext context) {
    final card = CurvedAnimation(
      parent: _c,
      curve: const Interval(0, 0.4, curve: Curves.easeOutBack),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: CurvedAnimation(parent: _c, curve: const Interval(0, 0.25)),
          child: const ColoredBox(color: Color(0xAA061A22)),
        ),
        const Confetti(),
        SafeArea(
          child: Center(
            child: ScaleTransition(
              scale: card,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 28),
                constraints: const BoxConstraints(maxWidth: 380),
                padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF16606B), Color(0xFF0C3743)],
                  ),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white24, width: 1.5),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x80000000),
                      blurRadius: 30,
                      offset: Offset(0, 14),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Level ${widget.level}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _message,
                      style: AppTheme.title.copyWith(fontSize: 32),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (var i = 0; i < 3; i++)
                          Padding(
                            padding: EdgeInsets.only(
                              bottom: i == 1 ? 14 : 0,
                              left: 4,
                              right: 4,
                            ),
                            child: ScaleTransition(
                              scale: CurvedAnimation(
                                parent: _c,
                                curve: Interval(
                                  0.35 + i * 0.17,
                                  (0.55 + i * 0.17).clamp(0, 1),
                                  curve: Curves.elasticOut,
                                ),
                              ),
                              child: Icon(
                                Icons.star_rounded,
                                size: i == 1 ? 76 : 60,
                                color: i < widget.stars
                                    ? AppColors.star
                                    : Colors.white.withValues(alpha: 0.15),
                                shadows: i < widget.stars
                                    ? const [
                                        Shadow(
                                          color: Color(0xAAFFB534),
                                          blurRadius: 18,
                                        ),
                                      ]
                                    : null,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${widget.moves} snakes freed · ${widget.mistakes == 0 ? 'no bumps' : '${widget.mistakes} bump${widget.mistakes == 1 ? '' : 's'}'}',
                      style: AppTheme.body,
                    ),
                    const SizedBox(height: 22),
                    if (widget.hasNext)
                      CustomButton(
                        label: 'Next Level',
                        icon: Icons.arrow_forward_rounded,
                        width: double.infinity,
                        height: 62,
                        fontSize: 21,
                        onPressed: widget.onNext,
                      )
                    else
                      const Padding(
                        padding: EdgeInsets.only(bottom: 6),
                        child: Text(
                          'You cleared every level. Amazing!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                          ),
                        ),
                      ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                            label: 'Replay',
                            icon: Icons.replay_rounded,
                            color: const Color(0xFF3F8FB3),
                            shade: const Color(0xFF285E78),
                            height: 52,
                            fontSize: 17,
                            onPressed: widget.onReplay,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomButton(
                            label: 'Home',
                            icon: Icons.home_rounded,
                            color: AppColors.accent,
                            shade: AppColors.accentDark,
                            height: 52,
                            fontSize: 17,
                            onPressed: widget.onHome,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
