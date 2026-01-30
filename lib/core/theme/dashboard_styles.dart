import 'package:flutter/material.dart';

class DashboardStyles {
  // Colors
  static const Color backgroundColor = Color(0xFFF8F9FB);
  static const Color cardColor = Colors.white;
  static const Color primaryBlue = Color(0xFF4A90E2);
  static const Color primaryGreen = Color(0xFF76D7C4);
  static const Color primaryPurple = Color(0xFFA29EF3);
  static const Color textPrimary = Color(0xFF2D3142);
  static const Color textSecondary = Color(0xFF7C7E8F);
  static const Color shadowColor = Color(0x1A000000);
  static const Color textColor = Color(0xFF2D3436);
  static const Color lightTextColor = Color(0xFF636E72);
  
  // Border Radius
  static const double cardBorderRadius = 20.0;
  static const double buttonBorderRadius = 12.0;
  static const double bottomNavBorderRadius = 24.0;
  
  // Shadow
  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: shadowColor,
      blurRadius: 10,
      offset: Offset(0, 4),
    ),
  ];
  
  // Text Styles
  static const TextStyle greetingTextStyle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: textPrimary,
  );
  
  static const TextStyle cardTitleTextStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: textPrimary,
  );
  
  static const TextStyle cardValueTextStyle = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: textPrimary,
  );
  
  static const TextStyle cardSubtitleTextStyle = TextStyle(
    fontSize: 14,
    color: textSecondary,
  );
  
  static const TextStyle sectionTitleTextStyle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: textPrimary,
  );

  static const TextStyle sectionTitleStyle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: textColor,
  );

  // Text Styles
  static const TextStyle greetingStyle = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: textColor,
  );
  
  static const TextStyle subtitleStyle = TextStyle(
    fontSize: 16,
    color: lightTextColor,
  );
  
  // Padding
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
}
