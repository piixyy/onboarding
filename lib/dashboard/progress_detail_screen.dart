import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/dashboard_styles.dart';

class ProgressDetailScreen extends StatelessWidget {
  final String title;
  final String value;
  final String unit;
  final double progress;
  final Color color;
  
  const ProgressDetailScreen({
    Key? key,
    required this.title,
    required this.value,
    required this.unit,
    required this.progress,
    required this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DashboardStyles.backgroundColor,
      appBar: AppBar(
        backgroundColor: DashboardStyles.backgroundColor,
        elevation: 0,
        title: Text(
          '$title Progress',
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
            // Progress Circle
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
                  SizedBox(
                    width: 200,
                    height: 200,
                    child: Stack(
                      children: [
                        SizedBox(
                          width: 200,
                          height: 200,
                          child: CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 20,
                            backgroundColor: DashboardStyles.backgroundColor,
                            valueColor: AlwaysStoppedAnimation<Color>(color),
                          ),
                        ),
                        Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${(progress * 100).toInt()}%',
                                style: const TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                  color: DashboardStyles.textPrimary,
                                ),
                              ),
                              Text(
                                'Complete',
                                style: DashboardStyles.cardSubtitleTextStyle,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    '$value $unit',
                    style: DashboardStyles.sectionTitleTextStyle,
                  ),
                  Text(
                    'of your daily goal',
                    style: DashboardStyles.cardSubtitleTextStyle,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: DashboardStyles.defaultPadding),
            
            // History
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
                    '7-Day History',
                    style: DashboardStyles.sectionTitleTextStyle,
                  ),
                  const SizedBox(height: 16),
                  _buildHistoryDay('Mon', '85%'),
                  _buildHistoryDay('Tue', '92%'),
                  _buildHistoryDay('Wed', '${(progress * 100).toInt()}%'),
                  _buildHistoryDay('Thu', '78%'),
                  _buildHistoryDay('Fri', '88%'),
                  _buildHistoryDay('Sat', '95%'),
                  _buildHistoryDay('Sun', '70%', isLast: true),
                ],
              ),
            ),
            
            const SizedBox(height: DashboardStyles.defaultPadding),
            
            // Motivation
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(DashboardStyles.defaultPadding),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(DashboardStyles.cardBorderRadius),
                border: Border.all(color: color.withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.emoji_events,
                    color: color,
                    size: 48,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Keep it up!',
                    style: DashboardStyles.cardTitleTextStyle.copyWith(
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'You\'re doing great. Stay consistent!',
                    style: DashboardStyles.cardSubtitleTextStyle,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildHistoryDay(String day, String percentage, {bool isLast = false}) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              day,
              style: DashboardStyles.cardSubtitleTextStyle,
            ),
            Text(
              percentage,
              style: DashboardStyles.cardTitleTextStyle.copyWith(
                color: color,
              ),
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
}