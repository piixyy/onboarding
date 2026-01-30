import 'package:flutter/material.dart';
import '../core/theme/dashboard_styles.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DashboardStyles.backgroundColor,
      appBar: AppBar(
        backgroundColor: DashboardStyles.backgroundColor,
        elevation: 0,
        title: const Text(
          'Notifications',
          style: DashboardStyles.sectionTitleTextStyle,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: DashboardStyles.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: const Center(
        child: Text(
          'Notifications Screen',
          style: DashboardStyles.cardTitleTextStyle,
        ),
      ),
    );
  }
}