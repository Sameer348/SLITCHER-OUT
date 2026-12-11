import 'dart:convert';

import 'package:flutter/services.dart';

import '../core/constants/app_constants.dart';
import '../models/level_model.dart';

/// Loads the bundled level pack (assets/levels/levels.json).
///
/// Levels are plain JSON so more can be added by re-running
/// tool/generate_levels.dart with a higher count, or by appending
/// hand-made entries; every level is validated by the test suite.
class LevelRepository {
  LevelRepository(this.levels);

  final List<LevelModel> levels;

  int get count => levels.length;

  LevelModel level(int number) =>
      levels[(number - 1).clamp(0, levels.length - 1)];

  static LevelRepository parse(String json) {
    final data = jsonDecode(json) as Map<String, dynamic>;
    final list = [
      for (final l in data['levels'] as List<dynamic>)
        LevelModel.fromJson(l as Map<String, dynamic>),
    ]..sort((a, b) => a.number.compareTo(b.number));
    return LevelRepository(list);
  }

  static Future<LevelRepository> load([AssetBundle? bundle]) async {
    final raw = await (bundle ?? rootBundle).loadString(
      AppConstants.levelsAsset,
    );
    return parse(raw);
  }
}
