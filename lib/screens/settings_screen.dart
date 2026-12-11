import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../game/widgets/obstacle_widget.dart';
import '../services/app_services.dart';
import '../services/sound_service.dart';
import '../widgets/animated_background.dart';
import '../widgets/custom_button.dart';
import '../widgets/snake_widget.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final storage = services.storage;
    return Scaffold(
      body: AnimatedBackground(
        animate: false,
        child: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppConstants.maxContentWidth,
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: Row(
                      children: [
                        RoundIconButton(
                          icon: Icons.arrow_back_rounded,
                          tooltip: 'Back',
                          onPressed: () {
                            services.sound.play(Sfx.tap);
                            Navigator.of(context).pop();
                          },
                        ),
                        const SizedBox(width: 14),
                        const Text('Settings', style: AppTheme.heading),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListenableBuilder(
                      listenable: storage,
                      builder: (context, _) => ListView(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(
                          16,
                          4,
                          16,
                          MediaQuery.paddingOf(context).bottom + 24,
                        ),
                        children: [
                          _Section(
                            title: 'Audio & feel',
                            children: [
                              _SwitchRow(
                                icon: Icons.volume_up_rounded,
                                label: 'Sound effects',
                                value: storage.soundOn,
                                onChanged: (v) {
                                  storage.setSound(v);
                                  if (v) services.sound.play(Sfx.tap);
                                },
                              ),
                              _SwitchRow(
                                icon: Icons.music_note_rounded,
                                label: 'Background music',
                                value: storage.musicOn,
                                onChanged: storage.setMusic,
                              ),
                              _SwitchRow(
                                icon: Icons.vibration_rounded,
                                label: 'Haptic feedback',
                                value: storage.hapticsOn,
                                onChanged: (v) {
                                  storage.setHaptics(v);
                                  services.haptics.selection();
                                },
                              ),
                            ],
                          ),
                          const _Section(
                            title: 'How to play',
                            children: [
                              ClipRect(
                                child: SizedBox(
                                  height: 70,
                                  child: DecorativeSnake(
                                    color: Color(0xFF3A8DFF),
                                    length: 6,
                                    cells: 12,
                                  ),
                                ),
                              ),
                              _Para(
                                'Every snake slides straight ahead in the direction its head points. '
                                'Tap a snake to send it off the board.',
                              ),
                              _Para(
                                'If another snake or a stone is in the way, the snake bumps and comes back. '
                                'Clear the board in the right order to free them all.',
                              ),
                              Row(
                                children: [
                                  ObstacleTile(size: 34),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: _Para(
                                      'Stones never move. Plan around them.',
                                    ),
                                  ),
                                ],
                              ),
                              _Para(
                                'Boosters are always free: Hint glows a snake that can leave, '
                                'Path Vision shows a route (or press and hold a snake), Undo brings the last snake back.',
                              ),
                              _Para(
                                'Stars: 3 for no bumps, 2 for up to two bumps, otherwise 1.',
                              ),
                            ],
                          ),
                          const _Section(
                            title: 'Privacy',
                            children: [
                              _Para(
                                'Slither Out has no ads, no analytics, no tracking and no accounts. '
                                'It never asks for your name, email, location, contacts, photos, camera or microphone.',
                              ),
                              _Para(
                                'The game works fully offline and does not send any data anywhere. '
                                'Your progress and settings are saved only on this device, '
                                'and are removed if you delete the app.',
                              ),
                              _Para(
                                'There are no in-app purchases or subscriptions.',
                              ),
                            ],
                          ),
                          _Section(
                            title: 'Progress',
                            children: [
                              _Para(
                                '${storage.completedCount} of ${services.levels.count} levels completed · '
                                '${storage.totalStars} stars',
                              ),
                              const SizedBox(height: 10),
                              CustomButton(
                                label: 'Reset progress',
                                icon: Icons.restart_alt_rounded,
                                color: AppColors.danger,
                                shade: const Color(0xFFA8302A),
                                height: 50,
                                fontSize: 16,
                                width: double.infinity,
                                onPressed: () => _confirmReset(context),
                              ),
                            ],
                          ),
                          const _Section(
                            title: 'About',
                            children: [
                              _Para(
                                '${AppConstants.appName} ${AppConstants.version}\n'
                                'An original, relaxing snake escape puzzle with 100 levels, each verified solvable. '
                                'All graphics are drawn in code and all sounds were synthesised for this game.',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final services = AppScope.of(context);
    services.sound.play(Sfx.tap);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog.adaptive(
        title: const Text('Reset progress?'),
        content: const Text(
          'All stars and unlocked levels will be cleared. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Reset',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    if (ok == true) await services.storage.resetProgress();
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 14),
    padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: AppColors.cardBorder),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        ...children,
      ],
    ),
  );
}

class _Para extends StatelessWidget {
  const _Para(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Text(text, style: AppTheme.body),
  );
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Icon(icon, color: Colors.white70),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        Switch.adaptive(
          value: value,
          onChanged: onChanged,
          activeTrackColor: AppColors.primary,
        ),
      ],
    ),
  );
}
