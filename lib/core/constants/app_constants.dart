/// App-wide constants.
class AppConstants {
  const AppConstants._();

  static const appName = 'Slither Out';
  static const tagline = 'A calm snake escape puzzle';
  static const version = '1.0.0';
  static const levelsAsset = 'assets/levels/levels.json';

  /// Max content width so layouts stay comfortable on iPad.
  static const maxContentWidth = 620.0;

  // Animation speeds (board cells per second).
  static const escapeSpeed = 16.0;
  static const bumpSpeed = 14.0;
  static const returnSpeed = 22.0;

  static const pathVisionDuration = Duration(milliseconds: 2600);
  static const hintDuration = Duration(milliseconds: 2400);
}
