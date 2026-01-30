import 'package:flutter/material.dart';
import '../app_colors.dart';

class ToggleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isToggled;
  final ValueChanged<bool> onToggle;

  const ToggleCard({
    super.key,
    required this.icon,
    required this.title,
    required this.isToggled,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryPurple.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: AppColors.primaryPurple,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Switch(
            value: isToggled,
            onChanged: onToggle,
            activeColor: AppColors.toggleActive,
            activeTrackColor: AppColors.toggleActive.withOpacity(0.3),
          ),
        ],
      ),
    );
  }
}