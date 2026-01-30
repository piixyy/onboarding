import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/dashboard_styles.dart';

class MoodDetailScreen extends StatelessWidget {
  const MoodDetailScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DashboardStyles.backgroundColor,
      appBar: AppBar(
        backgroundColor: DashboardStyles.backgroundColor,
        elevation: 0,
        title: const Text(
          'Mood Tracking',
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
            // Current Mood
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
                  Text(
                    'How are you feeling today?',
                    style: DashboardStyles.cardSubtitleTextStyle,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildMoodIcon('😢', 'Sad'),
                      _buildMoodIcon('😕', 'Neutral'),
                      _buildMoodIcon('😊', 'Good'),
                      _buildMoodIcon('😄', 'Great'),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: DashboardStyles.defaultPadding),
            
            // Mood History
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
                    'Mood History',
                    style: DashboardStyles.sectionTitleTextStyle,
                  ),
                  const SizedBox(height: 16),
                  _buildMoodHistory('Monday', '😊', 'Good'),
                  _buildMoodHistory('Tuesday', '😄', 'Great'),
                  _buildMoodHistory('Wednesday', '😊', 'Good'),
                  _buildMoodHistory('Thursday', '😕', 'Neutral'),
                  _buildMoodHistory('Friday', '😊', 'Good'),
                  _buildMoodHistory('Saturday', '😄', 'Great'),
                  _buildMoodHistory('Sunday', '😊', 'Good', isLast: true),
                ],
              ),
            ),
            
            const SizedBox(height: DashboardStyles.defaultPadding),
            
            // Mood Patterns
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
                    'Mood Patterns',
                    style: DashboardStyles.sectionTitleTextStyle,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'You tend to feel better on weekends and after exercise. Morning mood is generally more positive.',
                    style: DashboardStyles.cardSubtitleTextStyle,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: DashboardStyles.defaultPadding),
            
            // Tips
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(DashboardStyles.defaultPadding),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(0.1),
                borderRadius: BorderRadius.circular(DashboardStyles.cardBorderRadius),
                border: Border.all(color: Colors.amber.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.psychology,
                        color: Colors.amber,
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Wellness Tips',
                        style: DashboardStyles.cardTitleTextStyle.copyWith(
                          color: Colors.amber,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildTip('🌅', 'Start your day with gratitude'),
                  _buildTip('🧘', 'Practice mindfulness'),
                  _buildTip('👥', 'Connect with friends', isLast: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildMoodIcon(String emoji, String label) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
      },
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: DashboardStyles.backgroundColor,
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
            label,
            style: DashboardStyles.cardSubtitleTextStyle,
          ),
        ],
      ),
    );
  }
  
  Widget _buildMoodHistory(String day, String emoji, String mood, {bool isLast = false}) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              day,
              style: DashboardStyles.cardSubtitleTextStyle,
            ),
            Row(
              children: [
                Text(
                  emoji,
                  style: const TextStyle(fontSize: 24),
                ),
                const SizedBox(width: 8),
                Text(
                  mood,
                  style: DashboardStyles.cardTitleTextStyle,
                ),
              ],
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
  
  Widget _buildTip(String emoji, String text, {bool isLast = false}) {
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