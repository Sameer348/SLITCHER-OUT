import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

/// The two-tone "Slither Out" word mark.
class GameLogo extends StatelessWidget {
  const GameLogo({super.key, this.size = 52});

  final double size;

  @override
  Widget build(BuildContext context) {
    TextStyle style(Color c) => TextStyle(
      fontSize: size,
      height: 1.0,
      fontWeight: FontWeight.w900,
      letterSpacing: -1,
      color: c,
      shadows: const [
        Shadow(color: Color(0x66000000), offset: Offset(0, 4), blurRadius: 8),
      ],
    );
    return Semantics(
      header: true,
      label: 'Slither Out',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Slither', style: style(Colors.white)),
          Transform.translate(
            offset: Offset(size * 0.5, -size * 0.06),
            child: ShaderMask(
              shaderCallback: (r) => const LinearGradient(
                colors: [AppColors.accent, Color(0xFFFF7A45)],
              ).createShader(r),
              child: Text('Out!', style: style(Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}
