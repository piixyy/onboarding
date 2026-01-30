import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/dashboard_styles.dart';

class WeeklyAnalyticsScreen extends StatelessWidget {
  const WeeklyAnalyticsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DashboardStyles.backgroundColor,
      appBar: AppBar(
        backgroundColor: DashboardStyles.backgroundColor,
        elevation: 0,
        title: const Text(
          'Weekly Analytics',
          style: DashboardStyles.sectionTitleTextStyle,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: DashboardStyles.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(DashboardStyles.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary Card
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
                    'This Week\'s Summary',
                    style: DashboardStyles.sectionTitleTextStyle,
                  ),
                  const SizedBox(height: 16),
                  _buildSummaryItem('Average Steps', '8,234'),
                  _buildSummaryItem('Total Calories', '12,894'),
                  _buildSummaryItem('Avg Sleep', '7.2 hours'),
                  _buildSummaryItem('Water Intake', '12.6 liters', isLast: true),
                ],
              ),
            ),
            
            const SizedBox(height: DashboardStyles.defaultPadding),
            
            // Chart Area
            Container(
              width: double.infinity,
              height: 250,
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
                    'Steps Trend',
                    style: DashboardStyles.sectionTitleTextStyle,
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: DashboardStyles.backgroundColor,
                        borderRadius: BorderRadius.circular(DashboardStyles.cardBorderRadius),
                      ),
                      child: const Center(
                        child: Text(
                          'Chart Visualization\n(Implementation would go here)',
                          textAlign: TextAlign.center,
                          style: DashboardStyles.cardSubtitleTextStyle,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: DashboardStyles.defaultPadding),
            
            // Achievements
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
                    'Achievements',
                    style: DashboardStyles.sectionTitleTextStyle,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildAchievement('🏃', '7-Day Streak'),
                      _buildAchievement('💧', 'Hydration Hero'),
                      _buildAchievement('😴', 'Sleep Master'),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: DashboardStyles.defaultPadding),
            
            // Insights
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(DashboardStyles.defaultPadding),
              decoration: BoxDecoration(
                color: DashboardStyles.primaryBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(DashboardStyles.cardBorderRadius),
                border: Border.all(color: DashboardStyles.primaryBlue.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.lightbulb,
                        color: DashboardStyles.primaryBlue,
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Insights',
                        style: DashboardStyles.cardTitleTextStyle.copyWith(
                          color: DashboardStyles.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Your step count increased by 15% compared to last week. Keep up the great work! Consider maintaining your current routine.',
                    style: DashboardStyles.cardSubtitleTextStyle,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildSummaryItem(String label, String value, {bool isLast = false}) {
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
  
  Widget _buildAchievement(String emoji, String title) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: DashboardStyles.primaryGreen.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              emoji,
              style: const TextStyle(fontSize: 30),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: DashboardStyles.cardSubtitleTextStyle,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}