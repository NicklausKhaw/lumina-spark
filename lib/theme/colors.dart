import 'package:flutter/material.dart';

class LuminaColors {
  static const Color background = Color(0xFF121212);
  static const Color gridBackground = Color(0xFF1E1E1E);
  static const Color emptyCell = Color(0xFF2C2C2C);

  static const Color cyan = Color(0xFF00FFFF);
  static const Color magenta = Color(0xFFFF00FF);
  static const Color lime = Color(0xFF00FF00);
  static const Color green = Color(0xFF00FF00); // Alias for lime
  static const Color amber = Color(0xFFFFBF00);
  static const Color yellow = Color(0xFFFFBF00); // Alias for amber
  static const Color purple = Color(0xFF9D00FF); // Added for variety

  static const List<Color> pieceColors = [cyan, magenta, lime, amber, purple];

  static Color get randomColor =>
      pieceColors[DateTime.now().microsecond % pieceColors.length];
}
