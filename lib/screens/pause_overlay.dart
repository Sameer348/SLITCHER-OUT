import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../services/app_services.dart';
import '../services/sound_service.dart';
import '../widgets/custom_button.dart';

/// Pause menu: resume, restart, home and audio/haptic switches.
class PauseOverlay extends StatelessWidget {
  const PauseOverlay({
    super.key,
    required this.onResume,
    required this.onRestart,
    required this.onHome,
  });

  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final storage = services.storage;
    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          onTap: onResume,
          child: const ColoredBox(color: Color(0xB3061A22)),
        ),
        SafeArea(
          child: Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.85, end: 1),
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutBack,
              builder: (_, s, child) => Transform.scale(scale: s, child: child),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 28),
                constraints: const BoxConstraints(maxWidth: 360),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF16606B), Color(0xFF0C3743)],
                  ),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white24, width: 1.5),
                ),
                child: ListenableBuilder(
                  listenable: storage,
                  builder: (context, _) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Paused', style: AppTheme.title),
                      const SizedBox(height: 20),
                      CustomButton(
                        label: 'Resume',
                        icon: Icons.play_arrow_rounded,
                        width: double.infinity,
                        onPressed: onResume,
                      ),
                      const SizedBox(height: 12),
                      CustomButton(
                        label: 'Restart',
                        icon: Icons.refresh_rounded,
                        color: const Color(0xFF3F8FB3),
                        shade: const Color(0xFF285E78),
                        width: double.infinity,
                        height: 54,
                        onPressed: onRestart,
                      ),
                      const SizedBox(height: 12),
                      CustomButton(
                        label: 'Home',
                        icon: Icons.home_rounded,
                        color: AppColors.accent,
                        shade: AppColors.accentDark,
                        width: double.infinity,
                        height: 54,
                        onPressed: onHome,
                      ),
                      const SizedBox(height: 20),
                      _Toggle(
                        icon: Icons.volume_up_rounded,
                        label: 'Sound effects',
                        value: storage.soundOn,
                        onChanged: (v) {
                          storage.setSound(v);
                          if (v) services.sound.play(Sfx.tap);
                        },
                      ),
                      _Toggle(
                        icon: Icons.music_note_rounded,
                        label: 'Music',
                        value: storage.musicOn,
                        onChanged: storage.setMusic,
                      ),
                      _Toggle(
                        icon: Icons.vibration_rounded,
                        label: 'Haptics',
                        value: storage.hapticsOn,
                        onChanged: (v) {
                          storage.setHaptics(v);
                          services.haptics.selection();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({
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
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Icon(icon, color: Colors.white70, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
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
