import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/page_routes.dart';
import '../services/app_services.dart';
import '../widgets/animated_background.dart';
import '../widgets/custom_button.dart';
import '../widgets/game_logo.dart';
import '../widgets/snake_widget.dart';
import 'home_screen.dart';

/// Animated logo while levels and saved progress load from the device.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.load, required this.onLoaded});

  final Future<AppServices> Function() load;
  final ValueChanged<AppServices> onLoaded;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1900),
  )..forward();
  Object? _error;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    setState(() => _error = null);
    try {
      final results = await Future.wait<Object?>([
        widget.load(),
        Future<void>.delayed(const Duration(milliseconds: 2000)),
      ]);
      if (!mounted) return;
      widget.onLoaded(results.first! as AppServices);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).pushReplacement(fadeRoute(const HomeScreen()));
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final logoIn = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.1, 0.55, curve: Curves.elasticOut),
    );
    final fadeIn = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0, 0.3),
    );
    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FadeTransition(
                  opacity: fadeIn,
                  child: SizedBox.square(
                    dimension: 230,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 150,
                          height: 150,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.07),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                        ),
                        const DecorativeSnake(
                          color: AppColors.primary,
                          shape: SnakePathShape.circle,
                          length: 9,
                          speed: 3.2,
                          cells: 9,
                        ),
                        ScaleTransition(
                          scale: logoIn,
                          child: const Icon(
                            Icons.gesture_rounded,
                            size: 54,
                            color: Color(0xFFFFF3D6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                ScaleTransition(scale: logoIn, child: const GameLogo(size: 50)),
                const SizedBox(height: 10),
                FadeTransition(
                  opacity: fadeIn,
                  child: const Text(AppConstants.tagline, style: AppTheme.body),
                ),
                const SizedBox(height: 40),
                if (_error == null)
                  SizedBox(
                    width: 180,
                    child: AnimatedBuilder(
                      animation: _intro,
                      builder: (_, _) => ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: Curves.easeInOut.transform(_intro.value),
                          minHeight: 8,
                          backgroundColor: Colors.white12,
                          valueColor: const AlwaysStoppedAnimation(
                            AppColors.accent,
                          ),
                        ),
                      ),
                    ),
                  )
                else ...[
                  const Text(
                    'Something went wrong while loading.',
                    style: AppTheme.body,
                  ),
                  const SizedBox(height: 12),
                  CustomButton(
                    label: 'Try again',
                    width: 180,
                    height: 50,
                    onPressed: _start,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
