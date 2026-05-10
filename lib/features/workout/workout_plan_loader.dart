import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'workout_library_screen.dart';

class WorkoutPlanLoader extends StatefulWidget {
  const WorkoutPlanLoader({super.key});

  @override
  State<WorkoutPlanLoader> createState() => _WorkoutPlanLoaderState();
}

class _WorkoutPlanLoaderState extends State<WorkoutPlanLoader> {
  @override
  void initState() {
    super.initState();
    _prepareWorkoutLibrary();
  }

  Future<void> _prepareWorkoutLibrary() async {
  // 1. Let the animation play for 3 seconds
  await Future.delayed(const Duration(seconds: 3));

  if (mounted) {
    // 2. Navigate using MaterialPageRoute
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const WorkoutLibraryScreen(), // Ensure this class name is correct
      ),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(40.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Use a fitness-themed Lottie here! 
              // (e.g., a person running or weights lifting)
              Lottie.asset(
                'assets/lottie/splash.json', 
                height: 250,
                repeat: true,
              ),
              const SizedBox(height: 30),
              const Text(
                "Personalizing your routines...",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "Analyzing your fitness level and goals to find the best workouts.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}