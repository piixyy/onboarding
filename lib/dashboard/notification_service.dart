import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
  tz.initializeTimeZones();
  
  const AndroidInitializationSettings androidSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings initializationSettings = InitializationSettings(
    android: androidSettings,
  );
  
  // ✅ THE FIX: Your version specifically wants the name 'settings'
  await _notifications.initialize(
    settings: initializationSettings, // <--- This is the key label
    onDidReceiveNotificationResponse: (NotificationResponse details) {
      // Handle logic when the user taps the notification
    },
  );
}

  Future<void> requestPermissions() async {
    final androidPlugin = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    
    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission();
    }
  }

 Future<void> scheduleHealthReminderLoop() async {
  final List<int> hours = [8, 10, 12, 14, 16, 18, 20, 22];

  for (int hour in hours) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour);

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await _notifications.zonedSchedule(
      id: hour, 
      title: "💧 Time to Hydrate!",
      body: "Keep up the great work! Drink some water.",
      scheduledDate: scheduledDate,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'health_loop_channel',
          'Health Reminders',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      // 🗑️ REMOVED: uiLocalNotificationDateInterpretation (No longer needed!)
      
      // 🔄 KEEP THIS: This tells Android to repeat it daily at this hour
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }
}

  Future<void> cancelAll() async {
    await _notifications.cancelAll();
  }
}