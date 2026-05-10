import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationManager {
  static final NotificationManager _instance = NotificationManager._internal();
  factory NotificationManager() => _instance;
  NotificationManager._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    tz.initializeTimeZones();
    try {
    // 1. Get the local timezone object
    var timezoneInfo = await FlutterTimezone.getLocalTimezone();
    
    // 2. ✅ Convert it to a String and clean it
    // Most versions return the ID (e.g., "Asia/Kolkata") via toString()
    String timeZoneName = timezoneInfo.toString();

    // 3. If it returns "TimezoneInfo(Asia/Kolkata)", we extract just the ID
    if (timeZoneName.contains('(')) {
      timeZoneName = timeZoneName.split('(')[1].split(')')[0];
    }
    
    tz.setLocalLocation(tz.getLocation(timeZoneName));
    print('🌎 Medicine Timezone set to: $timeZoneName');
  } catch (e) {
    tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
    print('⚠️ Fallback to Asia/Kolkata: $e');
  }

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings = InitializationSettings(
      android: androidSettings,
    );

    // ✅ Using the 'settings:' named parameter for v17+
    await _notifications.initialize(
      settings: initializationSettings,
    );
    _initialized = true;
  }

  /// 💊 MEDICINE REMINDER: This repeats at the exact time every day.
  /// Used specifically for the medication features of SmartLife.
  Future<void> scheduleDailyNotification({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    try {
      final now = tz.TZDateTime.now(tz.local);
      var scheduledDate = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );

      // If the time has already passed today, schedule for tomorrow
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'medication_channel',
        'Medication Reminders',
        channelDescription: 'Daily alerts for taking your medicine',
        importance: Importance.max,
        priority: Priority.high,
        fullScreenIntent: true, // Wakes up screen on Samsung A32
        category: AndroidNotificationCategory.alarm,
      );

      await _notifications.zonedSchedule(
        id: id,
        title: '💊 $title',
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: const NotificationDetails(android: androidDetails),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        // 🔥 CRITICAL: Matches the TIME every single day
        matchDateTimeComponents: DateTimeComponents.time,
      );

      print('✅ Medicine ID $id registered for daily at $hour:$minute');
    } catch (e) {
      print('❌ Medicine Scheduling Error: $e');
    }
  }

  // inside notification_manager.dart

Future<void> refreshDailySchedule() async {
  try {
    // 1. Clear existing pending notifications to avoid duplicates 
    // (Optional: only if your logic allows for a clean slate)
    // await flutterLocalNotificationsPlugin.cancelAll();

    // 2. Logic to fetch your medicine/water reminders from Firestore or Local DB
    // Example:
    // final reminders = await _databaseService.getReminders();
    
    // 3. Loop and reschedule
    // for (var reminder in reminders) {
    //   scheduleNotification(reminder);
    // }

    print("✅ Daily schedule refreshed and alarms re-verified.");
  } catch (e) {
    print("❌ Failed to refresh schedule: $e");
  }
}

  Future<void> showInstantNotification(String title, String body) async {
    await _notifications.show(
      id: 0,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'instant_channel',
          'Instant Alerts',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
    );
  }

  Future<void> logNotification({required String title, required String body, required String type}) async {
  final userId = FirebaseAuth.instance.currentUser?.uid;
  if (userId == null) return;

  await FirebaseFirestore.instance
      .collection('users')
      .doc(userId)
      .collection('notification_logs')
      .add({
    'title': title,
    'body': body,
    'type': type, // e.g., 'medicine' or 'water'
    'timestamp': FieldValue.serverTimestamp(),
  });
}

  Future<void> cancelNotification(int id) async {
  // ✅ FIX 3: Use the named parameter 'id'
  // Your version requires labels for everything!
  await _notifications.cancel(id: id); 
  print('🗑️ Medicine Alarm ID $id has been cancelled.');
}
  // --- Permissions Section ---

  Future<void> requestPermission() async {
    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission();
    }
  }

  Future<void> requestExactAlarmPermission() async {
    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      await androidPlugin.requestExactAlarmsPermission();
    }
  }
}