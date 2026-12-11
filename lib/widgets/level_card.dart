import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

/// One tile in the level grid: number, stars, lock or "current" pulse.
class LevelCard extends StatelessWidget {
  const LevelCard({
    super.key,
    required this.number,
    required this.stars,
    required this.unlocked,
    required this.current,
    required this.onTap,
  });

  final int number;
  final int stars;
  final bool unlocked;
  final bool current;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final completed = stars > 0;
    final colors = !unlocked
        ? const [Color(0xFF34505E), Color(0xFF2A414D)]
        : current
        ? const [Color(0xFFFFCB5C), AppColors.accentDark]
        : completed
        ? const [Color(0xFF52D98F), AppColors.primaryDark]
        : const [Color(0xFF3F8FB3), Color(0xFF2B6A88)];
    return Semantics(
      button: unlocked,
      label: unlocked
          ? 'Level $number${completed ? ', $stars stars' : ''}${current ? ', current' : ''}'
          : 'Level $number, locked',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: unlocked ? onTap : null,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: colors,
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: current ? 0.9 : 0.18),
              width: current ? 2.5 : 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: current
                    ? const Color(0x88FFB534)
                    : const Color(0x33000000),
                blurRadius: current ? 16 : 6,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, c) {
              final s = c.maxWidth;
              return FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (unlocked)
                      Text(
                        '$number',
                        style: TextStyle(
                          fontSize: s * 0.34,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          shadows: const [
                            Shadow(
                              color: Color(0x55000000),
                              offset: Offset(0, 1.5),
                            ),
                          ],
                        ),
                      )
                    else
                      Icon(
                        Icons.lock_rounded,
                        color: Colors.white38,
                        size: s * 0.32,
                      ),
                    SizedBox(height: s * 0.04),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < 3; i++)
                          Icon(
                            Icons.star_rounded,
                            size: s * 0.2,
                            color: i < stars
                                ? AppColors.star
                                : Colors.white.withValues(
                                    alpha: unlocked ? 0.25 : 0.08,
                                  ),
                          ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
