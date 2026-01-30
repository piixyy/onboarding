import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../app_navigation.dart';
import '../custom_painters/sleep_graph_painter.dart';
import '../custom_painters/wave_painter.dart';
import '../widgets/app_bar.dart';
import '../widgets/schedule_card.dart';

class SleepTrackerScreen extends StatefulWidget {
  const SleepTrackerScreen({super.key});

  @override
  State<SleepTrackerScreen> createState() => _SleepTrackerScreenState();
}

class _SleepTrackerScreenState extends State<SleepTrackerScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: CustomAppBar(
        title: 'Sleep Tracker',
        onBackPressed: null,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWeeklyGraph(),
            const SizedBox(height: 20),
            _buildLastNightSleepCard(),
            const SizedBox(height: 24),
            _buildSectionHeader('Daily Sleep Schedule', showCheck: true),
            const SizedBox(height: 16),
            _buildTodaySchedule(),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyGraph() {
    return Container(
      height: 180,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Weekly Sleep',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Stack(
              children: [
                // Y-axis labels
                const Positioned(
                  left: 0,
                  top: 0,
                  bottom: 20,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('10h', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                      Text('8h', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                      Text('6h', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                      Text('4h', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                      Text('2h', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                      Text('0h', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                // Graph area
                Positioned(
                  left: 30,
                  right: 0,
                  top: 0,
                  bottom: 20,
                  child: CustomPaint(
                    painter: SleepGraphPainter(),
                  ),
                ),
                // X-axis labels
                const Positioned(
                  left: 30,
                  right: 0,
                  bottom: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Sun', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                      Text('Mon', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                      Text('Tue', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                      Text('Wed', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                      Text('Thu', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                      Text('Fri', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                      Text('Sat', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                // Tooltip for Thursday
                Positioned(
                  left: 200,
                  top: 30,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4C51BF),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      '43% increase',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLastNightSleepCard() {
    return Container(
      height: 140,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryBlue, AppColors.primaryPurple, AppColors.primaryPink],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryPurple.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Decorative waves
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: CustomPaint(
              size: const Size(double.infinity, 60),
              painter: WavePainter(),
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Last Night Sleep',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  '8h 20m',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, {bool showCheck = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        if (showCheck)
          GestureDetector(
            onTap: () => AppNavigation.navigateToSleepSchedule(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primaryPurple.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Check',
                style: TextStyle(
                  color: AppColors.primaryPurple,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTodaySchedule() {
    return Column(
      children: [
        ScheduleCard(
          icon: Icons.bedtime,
          title: 'Bedtime',
          time: '09:00 pm',
          subtitle: 'in 6 hours 22 minutes',
          isToggled: true,
        ),
        const SizedBox(height: 12),
        ScheduleCard(
          icon: Icons.alarm,
          title: 'Alarm',
          time: '05:10 am',
          subtitle: 'in 14 hours 30 minutes',
          isToggled: true,
        ),
      ],
    );
  }
}