import 'package:flutter/material.dart';
import '../core/theme/dashboard_styles.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/daily_health.dart';

class WeeklyAnalyticsScreen extends StatelessWidget {
  const WeeklyAnalyticsScreen({super.key});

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
          icon: const Icon(
            Icons.arrow_back,
            color: DashboardStyles.textPrimary,
          ),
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
                  const Text(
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

            // Chart/List Area
            Container(
              width: double.infinity,
              height: 300, // Slightly increased height for better visibility
              padding: const EdgeInsets.all(DashboardStyles.defaultPadding),
              decoration: BoxDecoration(
                color: DashboardStyles.cardColor,
                borderRadius: BorderRadius.circular(DashboardStyles.cardBorderRadius),
                boxShadow: DashboardStyles.cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Daily Breakdown',
                    style: DashboardStyles.sectionTitleTextStyle,
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: FutureBuilder<List<DailyHealth>>(
                      future: loadLast7Days(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }

                        if (!snapshot.hasData || snapshot.data!.isEmpty) {
                          return const Center(child: Text('No data available'));
                        }

                        final weeklyData = snapshot.data!;

                        // FIXED: Using ListView.builder instead of Column to handle overflow
                        return ListView.separated(
                          padding: EdgeInsets.zero,
                          itemCount: weeklyData.length,
                          separatorBuilder: (context, index) => const Divider(),
                          itemBuilder: (context, index) {
                            final day = weeklyData[index];
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                day.date,
                                style: DashboardStyles.cardTitleTextStyle,
                              ),
                              subtitle: Text(
                                'Steps: ${day.steps} • ${day.calories.toStringAsFixed(0)} kcal • ${day.distance.toStringAsFixed(2)} km',
                                style: DashboardStyles.cardSubtitleTextStyle,
                              ),
                            );
                          },
                        );
                      },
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
                  const Text(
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
                border: Border.all(
                  color: DashboardStyles.primaryBlue.withOpacity(0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.lightbulb, color: DashboardStyles.primaryBlue, size: 24),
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
                  const Text(
                    'Your step count increased by 15% compared to last week. Keep up the great work!',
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
            Text(label, style: DashboardStyles.cardSubtitleTextStyle),
            Text(value, style: DashboardStyles.cardTitleTextStyle),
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
            child: Text(emoji, style: const TextStyle(fontSize: 30)),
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

Future<List<DailyHealth>> loadLast7Days() async {
  final prefs = await SharedPreferences.getInstance();
  List<DailyHealth> data = [];

  for (int i = 6; i >= 0; i--) {
    final date = DateTime.now().subtract(Duration(days: i));
    final key = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    final steps = prefs.getInt('steps_$key') ?? 0;
    final calories = prefs.getDouble('calories_$key') ?? 0.0;
    final distance = prefs.getDouble('distance_$key') ?? 0.0;

    data.add(DailyHealth(
      date: key,
      steps: steps,
      calories: calories,
      distance: distance,
    ));
  }
  return data;
}