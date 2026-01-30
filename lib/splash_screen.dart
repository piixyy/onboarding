import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'onboarding/onboard_screen.dart';
import 'auth/login_screen.dart';
import 'health_info/health_info_screen.dart';
import 'dashboard/dashboard_screen.dart';


class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAppFlow();
  }

  Future<void> _checkAppFlow() async {
    final prefs = await SharedPreferences.getInstance();

    bool isOnboardingDone = prefs.getBool('isOnboardingDone') ?? false;
    bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    bool isHealthInfoDone = prefs.getBool('isHealthInfoDone') ?? false;

    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    if (!isOnboardingDone) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const OnboardScreen()),
      );
    } else if (!isLoggedIn) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    } else if (!isHealthInfoDone) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ProfileCompletionScreen()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 250, 242, 168),
      body: Center(
        child: Lottie.asset(
          'assets/lottie/splash.json',
          width: 260,
        ),
      ),
    );
  }
}
