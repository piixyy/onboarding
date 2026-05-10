import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

class AppointmentNotificationService {
  static final _notifications = FlutterLocalNotificationsPlugin();

  static Future<void> scheduleAppointmentReminder({
    required int id,
    required String doctorName,
    required DateTime appointmentDate,
    required String timeSlot,
  }) async {
    // 1. Calculate the reminder time (e.g., 1 hour before)
    final scheduledTime = tz.TZDateTime.from(
      appointmentDate.subtract(const Duration(seconds: 10)), // For testing, set to 10 seconds before
      tz.local,
    );

    // Don't schedule if the time has already passed
    if (scheduledTime.isBefore(tz.TZDateTime.now(tz.local))) return;

    // FIX: Updated zonedSchedule to match v17+ API
    await _notifications.zonedSchedule(
      id: id, // Named parameter required
      title: 'Upcoming Appointment', // Named parameter required
      body: 'You have a visit with $doctorName in 1 hour ($timeSlot)', // Named parameter required
      scheduledDate: scheduledTime, // Named parameter required
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'appointment_reminders',
          'Appointment Reminders',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      // In newer versions, we use matchDateTimeComponents or remove interpretation entirely
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }
}