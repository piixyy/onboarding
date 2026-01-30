import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/dashboard_styles.dart';

class AppointmentDetailScreen extends StatelessWidget {
  const AppointmentDetailScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DashboardStyles.backgroundColor,
      appBar: AppBar(
        backgroundColor: DashboardStyles.backgroundColor,
        elevation: 0,
        title: const Text(
          'Appointment Details',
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
                const SnackBar(content: Text('Edit appointment')),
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
            // Doctor Info Card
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
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: DashboardStyles.primaryBlue.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person,
                      color: DashboardStyles.primaryBlue,
                      size: 60,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Dr. Sarah Smith',
                    style: DashboardStyles.sectionTitleTextStyle,
                  ),
                  Text(
                    'Cardiologist',
                    style: DashboardStyles.cardSubtitleTextStyle.copyWith(
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: DashboardStyles.defaultPadding),
            
            // Appointment Details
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
                    'Appointment Information',
                    style: DashboardStyles.sectionTitleTextStyle,
                  ),
                  const SizedBox(height: 16),
                  _buildDetailItem('Date', 'Tomorrow'),
                  _buildDetailItem('Time', '10:00 AM'),
                  _buildDetailItem('Duration', '30 minutes'),
                  _buildDetailItem('Type', 'Regular Check-up'),
                  _buildDetailItem('Location', 'City Medical Center', isLast: true),
                ],
              ),
            ),
            
            const SizedBox(height: DashboardStyles.defaultPadding),
            
            // Preparation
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
                    'Preparation',
                    style: DashboardStyles.sectionTitleTextStyle,
                  ),
                  const SizedBox(height: 16),
                  _buildPrepItem('📋', 'Bring previous test results'),
                  _buildPrepItem('💊', 'List of current medications'),
                  _buildPrepItem('📝', 'Questions for the doctor', isLast: true),
                ],
              ),
            ),
            
            const SizedBox(height: DashboardStyles.defaultPadding),
            
            // Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Rescheduling appointment')),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(DashboardStyles.buttonBorderRadius),
                      ),
                      side: const BorderSide(color: DashboardStyles.primaryBlue),
                    ),
                    child: const Text(
                      'Reschedule',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: DashboardStyles.primaryBlue,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: DashboardStyles.defaultPadding),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      HapticFeedback.heavyImpact();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Appointment cancelled')),
                      );
                      Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(DashboardStyles.buttonBorderRadius),
                      ),
                    ),
                    child: const Text(
                      'Cancel',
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
  
  Widget _buildPrepItem(String emoji, String text, {bool isLast = false}) {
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
