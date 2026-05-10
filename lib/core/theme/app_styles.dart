import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppStyles {
  static const Color primaryColor = AppColors.scaffoldBackground;
  static const Color cardColor = AppColors.cardBackground;
  static const Color accentColor = AppColors.primary;
  static const Color textColor = AppColors.textPrimary;
  static const Color subtitleColor = AppColors.textSecondary;
  static const Color buttonColor = AppColors.button;
  static const Color disabledButtonColor = AppColors.disabledButton;

  // Card Decoration
  static BoxDecoration cardDecoration = BoxDecoration(
    color: cardColor,
    borderRadius: BorderRadius.circular(16),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.05),
        blurRadius: 10,
        offset: const Offset(0, 5),
      ),
    ],
  );

  // Button Shape
  static RoundedRectangleBorder buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  );
}
