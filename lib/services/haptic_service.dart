import 'package:flutter/services.dart';

/// Taptic feedback through Flutter's built-in HapticFeedback API.
class HapticService {
  bool enabled = true;

  void selection() {
    if (enabled) HapticFeedback.selectionClick();
  }

  void light() {
    if (enabled) HapticFeedback.lightImpact();
  }

  void medium() {
    if (enabled) HapticFeedback.mediumImpact();
  }

  void heavy() {
    if (enabled) HapticFeedback.heavyImpact();
  }
}
