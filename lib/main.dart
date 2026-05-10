import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:onboarding/health_info/unified_onboarding_screen.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:battery_optimization_helper/battery_optimization_helper.dart';
// Your existing imports
import 'firebase_options.dart';
import 'auth/login_screen.dart';
import 'auth/signup_screen.dart';
import 'dashboard/dashboard_screen.dart';
import 'auth/forgot_password_screen.dart';
import 'health_info/water_intake_screen.dart';
import 'auth/auth_gate.dart';
import 'services/simple_step_counter.dart';
import 'features/medicine_tracker/notifications/notification_manager.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_dotenv/flutter_dotenv.dart';


void main() async {
  // 1. Always first!
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: ".env");

  // 2. Initialize Firebase & Timezones
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  tz.initializeTimeZones();

  try {
    // 1. Get the object
    final timezoneResult = await FlutterTimezone.getLocalTimezone();
    
    // 2. Safely extract the ID string
    // If it's an object like TimezoneInfo(Asia/Kolkata, ...), 
    // we want just the 'Asia/Kolkata' part.
    String timeZoneName = timezoneResult.toString();
    
    // Logic to clean the string if it contains extra info
    if (timeZoneName.contains('(')) {
      timeZoneName = timeZoneName.split('(')[1].split(',')[0].trim();
    }
    
    tz.setLocalLocation(tz.getLocation(timeZoneName));
    print('🌎 Timezone successfully set to: $timeZoneName');
  } catch (e) {
    // Fallback: This ensures the app NEVER crashes on startup
    tz.setLocalLocation(tz.getLocation('Asia/Kolkata')); 
    print('⚠️ Timezone detection failed, using fallback Asia/Kolkata: $e');
  }
  
  // 3. 🔥 CRITICAL MISSING STEP: Initialize the Notification Manager 🔥
  // You must call init() before you can ask for permissions or schedule anything.
  await NotificationManager().init();

  // 4. Permissions (Essential for Samsung A32)
  // Requesting "Show Notifications" (Android 13+)
  await NotificationManager().requestPermission();
  // Requesting "Alarms & Reminders" (Android 12+)
  await NotificationManager().requestExactAlarmPermission();
  
  // 5. Battery Optimization check (Optional but recommended for background stability)
  await checkBackgroundStatus();

  // 6. Rest of your services
  await SimpleStepCounter().init();

  // 7. Setup sleep tracker channel
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'sleep_tracker_channel',
    'Sleep Tracker',
    description: 'Tracks user sleep activity in background',
    importance: Importance.low,
  );

  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);
  
  await initializeSleepService();

  // 🔄 REFRESH SCHEDULE: This is the "Insurance Policy"
  // Every time they open the app, we re-verify the alarms.
  await NotificationManager().refreshDailySchedule();

  

  runApp(const MyApp());
}

Future<void> checkBackgroundStatus() async {
  // 1. Check if the app is already "Unrestricted"
  final isOptimized = await BatteryOptimizationHelper.isBatteryOptimizationEnabled();

  if (isOptimized) {
    // 2. Show a dialog to the user explaining WHY they need to do this
    // "To keep your step tracking and hydration reminders accurate..."
    
    // 3. Open the specific settings page
    await BatteryOptimizationHelper.openBatteryOptimizationSettings();
  }
}

Future<void> initializeSleepService() async {
  final service = FlutterBackgroundService();
  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onStart,
      autoStart: true,
      isForegroundMode: true,
      notificationChannelId: 'sleep_tracker_channel',
      initialNotificationTitle: 'Sleep Tracker Active',
      initialNotificationContent: 'Monitoring inactivity...',
    ),
    iosConfiguration: IosConfiguration(),
  );
}

@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  WidgetsFlutterBinding.ensureInitialized();

  if (service is AndroidServiceInstance) {
    service.setAsForegroundService();
    service.setForegroundNotificationInfo(
      title: "Sleep Tracker: INITIALIZING",
      content: "Starting background engine...",
    );
  }

  if (Firebase.apps.isEmpty) {
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    } catch (e) {
      // Log error if needed
    }
  }

  Timer.periodic(const Duration(seconds: 30), (timer) async {
  final prefs = await SharedPreferences.getInstance();
  
  // 1. Use .get() instead of .getInt() to be type-flexible
  final dynamic bedtimeRaw = prefs.get('last_lock_time');
  final dynamic wakeupRaw = prefs.get('last_unlock_time');

  // 2. Update the notification to show if they are null or not
  if (service is AndroidServiceInstance) {
    service.setForegroundNotificationInfo(
      title: "Sleep Tracker",
      content: "Lock: ${bedtimeRaw != null} | Unlock: ${wakeupRaw != null}",
    );
  }

  // 3. Convert them to integers for the SleepProcessor
  if (bedtimeRaw != null && wakeupRaw != null) {
    final int bedtime = bedtimeRaw as int;
    final int wakeup = wakeupRaw as int;

    
    
    // Cleanup
    await prefs.remove('last_lock_time');
    await prefs.remove('last_unlock_time'); 
  }
});
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const AuthGate(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/forgot': (context) => const ForgotPasswordScreen(),
        '/health-info': (context) => const UnifiedOnboardingScreen(),
        '/water': (context) => const WaterIntakeScreen(),
      },
    );
  }
}