import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF0B63F6);
  static const Color primaryDark = Color(0xFF0049D8);
  static const Color accent = Color(0xFF7C3AED);
  static const Color success = Color(0xFF059669);
  static const Color error = Color(0xFFDC2626);
  static const Color warning = Color(0xFFD97706);

  static const Color backgroundLight = Color(0xFFFBFCFF);
  static const Color backgroundDark = Color(0xFF0B1120);
  static const Color surfaceLight = Colors.white;
  static const Color surfaceDark = Color(0xFF111827);
  static const Color borderLight = Color(0xFFE7ECF4);
  static const Color borderDark = Color(0xFF263244);
  static const Color textPrimaryLight = Color(0xFF111827);
  static const Color textSecondaryLight = Color(0xFF6B7280);
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFFCBD5E1);

  // Article colors for German nouns
  static const Color articleDer = Color(0xFF3B82F6); // Blue
  static const Color articleDie = Color(0xFFEC4899); // Pink/Red
  static const Color articleDas = Color(0xFF10B981); // Green

  // SRS rating colors
  static const Color ratingAgain = Color(0xFFEF4444);
  static const Color ratingHard = Color(0xFFD97706);
  static const Color ratingGood = Color(0xFF2563EB);
  static const Color ratingEasy = Color(0xFF059669);

  // Deck colors (user can pick from these)
  static const List<Color> deckColors = [
    Color(0xFF2563EB), // Blue
    Color(0xFFEC4899), // Pink
    Color(0xFF10B981), // Green
    Color(0xFFF59E0B), // Orange
    Color(0xFF8B5CF6), // Purple
    Color(0xFFEF4444), // Red
    Color(0xFF14B8A6), // Teal
    Color(0xFF6366F1), // Indigo
  ];
}
