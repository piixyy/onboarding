import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:onboarding/dashboard/dashboard_screen.dart';
import 'package:onboarding/auth/login_screen.dart';
import '/splash_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {

        // 🔄 Show splash while checking auth
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }

        // ✅ Logged in
        if (snapshot.hasData) {
          return const DashboardScreen();
        }

        // ❌ Not logged in
        return const LoginScreen();
      },
    );
  }
}
