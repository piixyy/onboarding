import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lottie/lottie.dart';
import 'package:onboarding/features/ai_diet/services/ai_service.dart';
import 'package:onboarding/features/ai_diet/models/user_model.dart';
import 'diet_dashboard_screen.dart';

class QuickLaunchScreen extends StatefulWidget {
  const QuickLaunchScreen({super.key});

  @override
  State<QuickLaunchScreen> createState() => _QuickLaunchScreenState();
}

class _QuickLaunchScreenState extends State<QuickLaunchScreen> {
  final AIService _aiService = AIService();

  @override
  void initState() {
    super.initState();
    _loadFromFirebaseAndLaunch();
  }

  Future<void> _loadFromFirebaseAndLaunch() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      // 1. Fetch the data your UnifiedOnboardingScreen saved to Firestore
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      
      if (!doc.exists) {
        // If profile isn't found, you might want to redirect to onboarding
        return;
      }

      final data = doc.data()!;
      final prefs = data['preferences'] as Map<String, dynamic>? ?? {};

      // 2. Reconstruct the NEW User model (Fixes all parameter errors)
      UserModel savedUser = UserModel(
        age: data['age']?.toString() ?? '',
        gender: data['gender']?.toString() ?? '',
        height: data['height']?.toString() ?? '',
        weight: data['weight']?.toString() ?? '',
        bmiValue: data['bmi']?.toString() ?? '0.0', // Resolves 'bmiValue' error
        goal: prefs['goal']?.toString() ?? '',
        fitnessLevel: prefs['fitnessLevel']?.toString() ?? 'Beginner', // Resolves 'fitnessLevel' error
        dietType: prefs['dietType']?.toString() ?? 'Classic', // Resolves 'dietType' error
        allergies: List<String>.from(prefs['allergies'] ?? []), // Resolves 'allergies' error
      );

      // 3. Small delay for the animation
      await Future.delayed(const Duration(seconds: 2));

      // 4. Auto-fetch today's diet plan
      final plan = await _aiService.fetchDietPlan(savedUser);

      if (mounted) {
        if (plan != null) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => DietDashboard(dietPlan: plan, user: savedUser),
            ),
          );
        } else {
          _showErrorAndRetry();
        }
      }
    } catch (e) {
      debugPrint("Error in QuickLaunch: $e");
      _showErrorAndRetry();
    }
  }

  void _showErrorAndRetry() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Couldn't connect to AI. Retrying...")),
    );
    Future.delayed(const Duration(seconds: 5), () => _loadFromFirebaseAndLaunch());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset('assets/animations/loading_sparkle.json', height: 250),
            const SizedBox(height: 20),
            const Text(
              "Welcome Back!",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const Text(
              "Syncing with your profile...", 
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}