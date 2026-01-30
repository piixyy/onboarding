// screens/calorie_goal_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_styles.dart';
import 'water_intake_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CalorieGoalScreen extends StatefulWidget {
  const CalorieGoalScreen({Key? key}) : super(key: key);

  @override
  State<CalorieGoalScreen> createState() => _CalorieGoalScreenState();
}

class _CalorieGoalScreenState extends State<CalorieGoalScreen>
    with TickerProviderStateMixin {
  final TextEditingController _calorieController = TextEditingController(
    text: "2000",
  );

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final _formKey = GlobalKey<FormState>();
  int _selectedCalories = 2000;

  Future<void> saveCalorieGoal(int calorieGoal) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'calorieGoal': calorieGoal,
    }, SetOptions(merge: true));
  }

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeIn));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));

    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _calorieController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }


  // ✅ SKIP BUTTON
  void _skipPressed() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const WaterIntakeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyles.primaryColor,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const SizedBox(height: 20),

                    // STEP INDICATOR
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        "Step 2 of 3",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppStyles.subtitleColor,
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),

                    const Text(
                      "Set Your Daily Goal",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: AppStyles.textColor,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 40),

                    // PROGRESS CIRCLE
                    SizedBox(
                      height: 200,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 180,
                            height: 180,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox(
                                  width: 160,
                                  height: 160,
                                  child: CircularProgressIndicator(
                                    value: 0.7,
                                    strokeWidth: 12,
                                    backgroundColor: Colors.grey.withOpacity(
                                      0.2,
                                    ),
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                          Colors.orange,
                                        ),
                                  ),
                                ),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      "$_selectedCalories",
                                      style: const TextStyle(
                                        fontSize: 32,
                                        fontWeight: FontWeight.bold,
                                        color: AppStyles.textColor,
                                      ),
                                    ),
                                    const Text(
                                      "kcal goal",
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                        color: AppStyles.subtitleColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 40),

                    // INPUT CARD
                    Container(
                      decoration: AppStyles.cardDecoration,
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Daily Calorie Goal",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppStyles.textColor,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _calorieController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            onChanged: (value) {
                              final v = int.tryParse(value);
                              if (v != null) {
                                setState(() => _selectedCalories = v);
                              }
                            },
                            validator: (value) {
                              final v = int.tryParse(value ?? '');
                              if (v == null || v < 1200 || v > 4000) {
                                return 'Enter 1200–4000 kcal';
                              }
                              return null;
                            },
                            decoration: InputDecoration(
                              hintText: "2000 kcal",
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              filled: true,
                              fillColor: Colors.grey.withOpacity(0.1),
                              suffixText: "kcal",
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 40),

                    // BUTTONS
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _skipPressed,
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: AppStyles.buttonColor,
                              ),
                              shape: AppStyles.buttonShape,
                            ),
                            child: const Text("Skip for now"),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              int selectedCalories =
                                  1800; // ← your selected value

                              await saveCalorieGoal(selectedCalories);

                              Navigator.pushNamed(context, '/water');
                            },
                            child: const Text("Next"),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
