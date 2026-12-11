import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/page_routes.dart';
import '../services/app_services.dart';
import '../services/sound_service.dart';
import '../widgets/animated_background.dart';
import '../widgets/custom_button.dart';
import '../widgets/game_logo.dart';
import '../widgets/snake_widget.dart';
import 'gameplay_screen.dart';
import 'level_selection_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final storage = services.storage;
    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppConstants.maxContentWidth,
              ),
              child: ListenableBuilder(
                listenable: storage,
                builder: (context, _) {
                  final current = storage.currentLevel;
                  return LayoutBuilder(
                    builder: (context, c) {
                      final compact = c.maxHeight < 640;
                      // Scrolls only if large accessibility text makes
                      // the content taller than the screen.
                      return SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minHeight: c.maxHeight),
                          child: IntrinsicHeight(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                              ),
                              child: Column(
                                children: [
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: Alignment.centerLeft,
                                          child: Row(
                                            children: [
                                              _StatChip(
                                                icon: Icons.star_rounded,
                                                color: AppColors.star,
                                                label: '${storage.totalStars}',
                                              ),
                                              const SizedBox(width: 8),
                                              _StatChip(
                                                icon:
                                                    Icons.check_circle_rounded,
                                                color: AppColors.primary,
                                                label:
                                                    '${storage.completedCount}/${services.levels.count}',
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      RoundIconButton(
                                        icon: storage.soundOn
                                            ? Icons.volume_up_rounded
                                            : Icons.volume_off_rounded,
                                        tooltip: storage.soundOn
                                            ? 'Sound on'
                                            : 'Sound off',
                                        size: 44,
                                        onPressed: () {
                                          storage.setSound(!storage.soundOn);
                                          services.sound.play(Sfx.tap);
                                        },
                                      ),
                                      const SizedBox(width: 8),
                                      RoundIconButton(
                                        icon: storage.hapticsOn
                                            ? Icons.vibration_rounded
                                            : Icons.mobile_off_rounded,
                                        tooltip: storage.hapticsOn
                                            ? 'Haptics on'
                                            : 'Haptics off',
                                        size: 44,
                                        onPressed: () {
                                          storage.setHaptics(
                                            !storage.hapticsOn,
                                          );
                                          services.haptics.selection();
                                          services.sound.play(Sfx.tap);
                                        },
                                      ),
                                    ],
                                  ),
                                  const Spacer(),
                                  GameLogo(size: compact ? 46 : 62),
                                  const SizedBox(height: 8),
                                  const Text(
                                    AppConstants.tagline,
                                    style: AppTheme.body,
                                  ),
                                  // The snake takes whatever height is left (up to 170).
                                  Expanded(
                                    flex: 5,
                                    child: Center(
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          maxHeight: 170,
                                        ),
                                        child: const DecorativeSnake(
                                          color: AppColors.primary,
                                          length: 8,
                                          speed: 2.4,
                                          cells: 9,
                                        ),
                                      ),
                                    ),
                                  ),
                                  _LevelBadge(
                                    level: current,
                                    allDone: storage.allCompleted,
                                  ),
                                  const SizedBox(height: 14),
                                  CustomButton(
                                    label: storage.completedCount == 0
                                        ? 'Play'
                                        : 'Play Level $current',
                                    icon: Icons.play_arrow_rounded,
                                    height: 70,
                                    fontSize: 24,
                                    width: double.infinity,
                                    onPressed: () {
                                      services.sound.play(Sfx.tap);
                                      Navigator.of(context).push(
                                        fadeRoute(
                                          GameplayScreen(levelNumber: current),
                                        ),
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 14),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: CustomButton(
                                          label: 'Levels',
                                          icon: Icons.grid_view_rounded,
                                          color: const Color(0xFF3F8FB3),
                                          shade: const Color(0xFF285E78),
                                          height: 56,
                                          fontSize: 18,
                                          onPressed: () {
                                            services.sound.play(Sfx.tap);
                                            Navigator.of(context).push(
                                              fadeRoute(
                                                const LevelSelectionScreen(),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: CustomButton(
                                          label: 'Settings',
                                          icon: Icons.settings_rounded,
                                          color: AppColors.accent,
                                          shade: AppColors.accentDark,
                                          height: 56,
                                          fontSize: 18,
                                          onPressed: () {
                                            services.sound.play(Sfx.tap);
                                            Navigator.of(context).push(
                                              fadeRoute(const SettingsScreen()),
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 18),
                                  const Text(
                                    'No ads · No tracking · Plays offline',
                                    style: TextStyle(
                                      color: Colors.white38,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LevelBadge extends StatelessWidget {
  const _LevelBadge({required this.level, required this.allDone});

  final int level;
  final bool allDone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Text(
        allDone
            ? 'All levels cleared — replay any time!'
            : 'Current level: $level',
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 6, 12, 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
          ),
        ],
      ),
    );
  }
}
