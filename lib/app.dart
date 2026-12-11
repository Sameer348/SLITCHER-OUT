import 'package:flutter/material.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'services/app_services.dart';

/// Root widget. Services are created by the splash screen and then made
/// available above the navigator so every route can reach them.
class SlitherOutApp extends StatefulWidget {
  const SlitherOutApp({super.key});

  @override
  State<SlitherOutApp> createState() => _SlitherOutAppState();
}

class _SlitherOutAppState extends State<SlitherOutApp> {
  AppServices? _services;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Pause music in the background; progress is written as it changes,
    // so nothing is lost if iOS ends the app while it is suspended.
    _lifecycle = AppLifecycleListener(
      onHide: () => _services?.sound.setInBackground(true),
      onShow: () => _services?.sound.setInBackground(false),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      builder: (context, child) {
        final services = _services;
        final scaled = MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: child ?? const SizedBox.shrink(),
        );
        return services == null
            ? scaled
            : AppScope(services: services, child: scaled);
      },
      home: SplashScreen(
        load: AppServices.create,
        onLoaded: (s) => setState(() => _services = s),
      ),
    );
  }
}
