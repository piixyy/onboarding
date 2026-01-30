import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/dashboard_styles.dart';
import '../models/health_data.dart';

class ActivityDetailScreen extends StatelessWidget {
  final Activity activity;
  
  const ActivityDetailScreen({
    Key? key,
    required this.activity,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DashboardStyles.backgroundColor,
      appBar: AppBar(
        backgroundColor: DashboardStyles.backgroundColor,
        elevation: 0,
        title: Text(
          activity.name,
          style: DashboardStyles.sectionTitleTextStyle,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: DashboardStyles.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: DashboardStyles.primaryBlue),
            onPressed: () {
              HapticFeedback.lightImpact();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Edit activity')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(DashboardStyles.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Activity Info Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(DashboardStyles.largePadding),
              decoration: BoxDecoration(
                color: DashboardStyles.cardColor,
                borderRadius: BorderRadius.circular(DashboardStyles.cardBorderRadius),
                boxShadow: DashboardStyles.cardShadow,
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: activity.iconColor.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      activity.icon,
                      color: activity.iconColor,
                      size: 48,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    activity.name,
                    style: DashboardStyles.sectionTitleTextStyle,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    activity.time,
                    style: DashboardStyles.cardSubtitleTextStyle.copyWith(
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: DashboardStyles.defaultPadding),
            
            // Activity Details
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(DashboardStyles.defaultPadding),
              decoration: BoxDecoration(
                color: DashboardStyles.cardColor,
                borderRadius: BorderRadius.circular(DashboardStyles.cardBorderRadius),
                boxShadow: DashboardStyles.cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Activity Details',
                    style: DashboardStyles.sectionTitleTextStyle,
                  ),
                  const SizedBox(height: 16),
                  _buildDetailItem('Duration', '30 minutes'),
                  _buildDetailItem('Intensity', 'Moderate'),
                  _buildDetailItem('Calories Burned', '150 kcal'),
                  _buildDetailItem('Frequency', 'Daily', isLast: true),
                ],
              ),
            ),
            
            const SizedBox(height: DashboardStyles.defaultPadding),
            
            // Benefits
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(DashboardStyles.defaultPadding),
              decoration: BoxDecoration(
                color: DashboardStyles.cardColor,
                borderRadius: BorderRadius.circular(DashboardStyles.cardBorderRadius),
                boxShadow: DashboardStyles.cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Benefits',
                    style: DashboardStyles.sectionTitleTextStyle,
                  ),
                  const SizedBox(height: 16),
                  _buildBenefit('✨', 'Improves flexibility'),
                  _buildBenefit('💪', 'Builds core strength'),
                  _buildBenefit('🧘', 'Reduces stress', isLast: true),
                ],
              ),
            ),
            
            const SizedBox(height: DashboardStyles.defaultPadding),
            
            // Complete Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  HapticFeedback.heavyImpact();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${activity.name} completed!')),
                  );
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: activity.iconColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(DashboardStyles.buttonBorderRadius),
                  ),
                ),
                child: const Text(
                  'Mark as Complete',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildDetailItem(String label, String value, {bool isLast = false}) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: DashboardStyles.cardSubtitleTextStyle,
            ),
            Text(
              value,
              style: DashboardStyles.cardTitleTextStyle,
            ),
          ],
        ),
        if (!isLast) ...[
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
  
  Widget _buildBenefit(String emoji, String text, {bool isLast = false}) {
    return Column(
      children: [
        Row(
          children: [
            Text(
              emoji,
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: DashboardStyles.cardSubtitleTextStyle,
              ),
            ),
          ],
        ),
        if (!isLast) const SizedBox(height: 12),
      ],
    );
  }
}