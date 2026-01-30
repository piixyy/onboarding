import 'package:flutter/material.dart';
import 'package:onboarding/core/theme/dashboard_styles.dart';

class SectionTitle extends StatelessWidget {
  final String title;
  final VoidCallback? onViewAll;
  
  const SectionTitle({
    Key? key,
    required this.title,
    this.onViewAll,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: DashboardStyles.defaultPadding,
        vertical: DashboardStyles.smallPadding,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: DashboardStyles.sectionTitleTextStyle,
          ),
          if (onViewAll != null)
            GestureDetector(
              onTap: onViewAll,
              child: Text(
                'View All',
                style: DashboardStyles.cardSubtitleTextStyle.copyWith(
                  color: DashboardStyles.primaryBlue,
                ),
              ),
            ),
        ],
      ),
    );
  }
}