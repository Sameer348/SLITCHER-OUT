import 'package:flutter/material.dart';

/// Brand palette shared by every screen.
class AppColors {
  const AppColors._();

  // Background: deep jungle teal.
  static const bgTop = Color(0xFF0E4D57);
  static const bgBottom = Color(0xFF0A2E3B);
  static const bgGlow = Color(0xFF1FA38A);

  // Board.
  static const board = Color(0xFFF7F0E1);
  static const boardEdge = Color(0xFFE3D5B8);
  static const boardDot = Color(0xFFD9C9A8);
  static const boardShadow = Color(0x66000000);

  // Obstacles (stones).
  static const stoneLight = Color(0xFF9AA3AE);
  static const stoneDark = Color(0xFF5D6673);

  // UI.
  static const accent = Color(0xFFFFB534);
  static const accentDark = Color(0xFFD9822B);
  static const primary = Color(0xFF3CCB7F);
  static const primaryDark = Color(0xFF1F9A5B);
  static const danger = Color(0xFFF2483F);
  static const card = Color(0x1FFFFFFF);
  static const cardBorder = Color(0x33FFFFFF);
  static const textPrimary = Colors.white;
  static const textSecondary = Color(0xB3FFFFFF);
  static const textDark = Color(0xFF233041);
  static const star = Color(0xFFFFD23F);
  static const locked = Color(0xFF3A5563);

  /// Snake body colours. Touching snakes never share a colour.
  static const snakes = <Color>[
    Color(0xFF45C766), // green
    Color(0xFFFF8A3D), // orange
    Color(0xFF3A8DFF), // blue
    Color(0xFFFF5C8A), // pink
    Color(0xFF9B5CFF), // purple
    Color(0xFFFFC53C), // yellow
    Color(0xFF1FC2C2), // teal
    Color(0xFFF2483F), // red
    Color(0xFFA0D53A), // lime
    Color(0xFFB9825A), // caramel
  ];

  static Color snake(int index) => snakes[index % snakes.length];
}
