import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:onboarding/features/ai_diet/models/user_model.dart';
import 'package:onboarding/features/ai_diet/services/ai_service.dart';
import 'package:onboarding/features/ai_diet/screens/diet_dashboard_screen.dart';

class DietPlanLoader extends StatefulWidget {
  final UserModel user;
  const DietPlanLoader({super.key, required this.user});

  @override
  State<DietPlanLoader> createState() => _DietPlanLoaderState();
}

class _DietPlanLoaderState extends State<DietPlanLoader> {
  final AIService _aiService = AIService();

  @override
  void initState() {
    super.initState();
    _generatePlan();
  }

  Future<void> _generatePlan() async {
    final plan = await _aiService.fetchDietPlan(widget.user);

    if (mounted) {
      if (plan != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => DietDashboard(dietPlan: plan, user: widget.user),
          ),
        );
      } else {
        // Handle error
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to generate plan.")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset('assets/lottie/loader.json', height: 200),
            const SizedBox(height: 20),
            const Text("AI is crafting your plan...", 
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}