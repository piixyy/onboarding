import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'firebase_options.dart';
import 'splash_screen.dart';
import 'auth/login_screen.dart';
import 'auth/signup_screen.dart';
import 'dashboard/dashboard_screen.dart';
import 'auth/forgot_password_screen.dart';
import 'health_info/health_info_screen.dart';
import 'health_info/calorie_goal_screen.dart';
import 'health_info/water_intake_screen.dart';
import 'auth/auth_gate.dart';
import 'services/simple_step_counter.dart';
import 'features/medicine_tracker/notifications/NotificationManager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  tz.initializeTimeZones();
  await SimpleStepCounter().init();

  runApp(const MyApp());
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
        '/health-info': (context) => const ProfileCompletionScreen(),
        '/calorie': (context) => const CalorieGoalScreen(),
        '/water': (context) => const WaterIntakeScreen(),
      },
    );
  }
}
