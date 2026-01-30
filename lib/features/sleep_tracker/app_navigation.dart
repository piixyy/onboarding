import 'package:flutter/material.dart';
import 'screens/add_alarm_screen.dart';
import 'screens/sleep_schedule_screen.dart';

class AppNavigation {
  static void navigateToSleepSchedule(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const SleepScheduleScreen(),
      ),
    );
  }

  static void navigateToAddAlarm(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddAlarmScreen(),
      ),
    );
  }

  static void goBack(BuildContext context) {
    Navigator.pop(context);
  }
}
