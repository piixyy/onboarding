import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UnifiedOnboardingScreen extends StatefulWidget {
  const UnifiedOnboardingScreen({super.key});

  @override
  State<UnifiedOnboardingScreen> createState() =>
      _UnifiedOnboardingScreenState();
}

class _UnifiedOnboardingScreenState extends State<UnifiedOnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;
  bool isAnalyzing = false;

  // --- BIO DATA ---
  String gender = 'Female';
  final TextEditingController ageController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController heightController = TextEditingController();

  // --- FITNESS DATA (Now Nullable for Validation) ---
  String? selectedGoal;
  String? level;
  String? time;
  String? limits;

  // --- DIET DATA ---
  String? dietType;
  List<String> selectedAllergies = [];

  // ---------------- VALIDATIONS ----------------

  String? _validateBioInputs() {
    int? age = int.tryParse(ageController.text.trim());
    double? weight = double.tryParse(weightController.text.trim());
    double? height = double.tryParse(heightController.text.trim());

    if (ageController.text.trim().isEmpty ||
        weightController.text.trim().isEmpty ||
        heightController.text.trim().isEmpty) {
      return "All fields are required";
    }

    if (age == null || age < 10 || age > 100) {
      return "Enter valid age (10-100)";
    }

    if (weight == null || weight < 30 || weight > 250) {
      return "Enter valid weight (30-250 kg)";
    }

    if (height == null || height < 100 || height > 250) {
      return "Enter valid height (100-250 cm)";
    }

    return null;
  }

  String? _validateSelections() {
    switch (_currentPage) {
      case 1:
        if (selectedGoal == null) return "Please select your goal";
        break;
      case 2:
        if (level == null) return "Please select fitness level";
        break;
      case 3:
        if (time == null) return "Please select workout duration";
        break;
      case 4:
        if (limits == null) return "Please select physical limitation";
        break;
      case 5:
        if (dietType == null) return "Please select diet preference";
        break;
      case 6:
        if (selectedAllergies.isEmpty)
          return "Please select at least one allergy option";
        break;
    }
    return null;
  }

  // ---------------- NAVIGATION ----------------

  void _nextPage() {
    if (_currentPage == 0) {
      String? bioError = _validateBioInputs();
      if (bioError != null) {
        _showError(bioError);
        return;
      }
    }

    String? selectionError = _validateSelections();
    if (selectionError != null) {
      _showError(selectionError);
      return;
    }

    if (_currentPage < 7) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.ease,
      );
    } else {
      _finishOnboarding();
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.red[400],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // ---------------- FIREBASE SAVE ----------------

  Future<void> _finishOnboarding() async {
    setState(() => isAnalyzing = true);

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      double w = double.tryParse(weightController.text) ?? 0.0;
      double h = double.tryParse(heightController.text) ?? 1.0;

      if (h == 0) h = 1.0;

      double bmi = w / ((h / 100) * (h / 100));

      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'profileCompleted': true,
        'age': ageController.text,
        'gender': gender,
        'height': heightController.text,
        'weight': weightController.text,
        'bmi': bmi.toStringAsFixed(1),
        'preferences': {
          'goal': selectedGoal,
          'fitnessLevel': level,
          'preferredDuration': time,
          'limitations': limits,
          'dietType': dietType,
          'allergies': selectedAllergies,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        // ✅ Water goal will be merged from WaterIntakeScreen
      }, SetOptions(merge: true));

      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        Navigator.pushReplacementNamed(context, '/dashboard');
      }
    } catch (e) {
      debugPrint("Error: $e");
    } finally {
      if (mounted) setState(() => isAnalyzing = false);
    }
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    if (isAnalyzing) return _buildAnalyzingScreen();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF8F9FE), Color(0xFFEEF2FF)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom App Bar with Progress
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 16.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          "Step ${_currentPage + 1} of 8",
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          "${((_currentPage + 1) / 8 * 100).toInt()}%",
                          style: TextStyle(
                            color: const Color(0xFF6366F1),
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      height: 6,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        color: Colors.grey[200],
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width:
                              MediaQuery.of(context).size.width *
                                  ((_currentPage + 1) / 8) -
                              48,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(3),
                            gradient: const LinearGradient(
                              colors: [Color(0xFF818CF8), Color(0xFF6366F1)],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // PageView
              Expanded(
                child: PageView(
                  controller: _controller,
                  onPageChanged: (int page) =>
                      setState(() => _currentPage = page),
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildBioStep(),
                    _buildGoalStep(),
                    _buildLevelStep(),
                    _buildDurationStep(),
                    _buildLimitationStep(),
                    _buildDietStep(),
                    _buildAllergyStep(),
                    _buildSummaryStep(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- STEP BUILDERS ----------------

  Widget _buildBioStep() {
    return _buildBaseStep(
      title: "Let's get your vitals",
      subtitle: "This helps us personalize your fitness journey",
      child: Column(
        children: [
          _buildTextField(ageController, "Age", Icons.calendar_today),
          _buildTextField(
            weightController,
            "Weight (kg)",
            Icons.monitor_weight,
          ),
          _buildTextField(heightController, "Height (cm)", Icons.height),
          const SizedBox(height: 24),
          Text(
            "Gender",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildGenderBtn("Male"),
              const SizedBox(width: 20),
              _buildGenderBtn("Female"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGoalStep() => _buildSelectionStep(
    "What is your main goal?",
    "Choose what you want to achieve",
    ["Lose Weight", "Build Muscle", "Stay Fit"],
    (val) => setState(() => selectedGoal = val),
  );

  Widget _buildLevelStep() => _buildSelectionStep(
    "Your fitness level?",
    "Be honest, we'll tailor everything for you",
    ["Beginner", "Intermediate", "Pro"],
    (val) => setState(() => level = val),
  );

  Widget _buildDurationStep() => _buildSelectionStep(
    "Workout duration?",
    "How much time can you dedicate?",
    ["15 mins", "30 mins", "45 mins", "60+ mins"],
    (val) => setState(() => time = val),
  );

  Widget _buildLimitationStep() => _buildSelectionStep(
    "Physical limitations?",
    "Let us know if you have any concerns",
    ["None", "Knee Pain", "Back Pain", "Shoulder"],
    (val) => setState(() => limits = val),
  );

  Widget _buildDietStep() => _buildSelectionStep(
    "Dietary preference?",
    "We'll customize meal plans for you",
    ["Classic", "Vegan", "Keto", "Paleo"],
    (val) => setState(() => dietType = val),
  );

  Widget _buildAllergyStep() {
    List<String> options = ["Nuts", "Dairy", "Gluten", "None"];

    return _buildBaseStep(
      title: "Any Allergies?",
      subtitle: "Select all that apply",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: options.map((opt) {
              bool isSelected = selectedAllergies.contains(opt);
              return FilterChip(
                label: Text(opt),
                selected: isSelected,
                backgroundColor: Colors.white,
                selectedColor: const Color(0xFFEEF2FF),
                checkmarkColor: const Color(0xFF6366F1),
                labelStyle: TextStyle(
                  color: isSelected
                      ? const Color(0xFF6366F1)
                      : Colors.grey[700],
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
                side: BorderSide(
                  color: isSelected
                      ? const Color(0xFF6366F1)
                      : Colors.grey[300]!,
                  width: 1,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                onSelected: (s) {
                  setState(() {
                    if (s) {
                      selectedAllergies.add(opt);
                    } else {
                      selectedAllergies.remove(opt);
                    }
                  });
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryStep() {
    return _buildBaseStep(
      title: "Ready to transform?",
      subtitle: "Your personalized plan is ready",
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 0,
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: const Column(
              children: [
                Icon(Icons.check_circle, size: 80, color: Color(0xFF10B981)),
                SizedBox(height: 20),
                Text(
                  "All Set!",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                _buildSummaryItem("Goal", selectedGoal ?? ''),
                _buildSummaryItem("Diet", dietType ?? ''),
                _buildSummaryItem("Fitness Level", level ?? ''),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            "We'll calculate your BMI and daily calories now.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Color(0xFF6B7280), fontSize: 14),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: Color(0xFF1F2937),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- REUSABLE UI ----------------

  Widget _buildBaseStep({
    required String title,
    String? subtitle,
    required Widget child,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
          const SizedBox(height: 30),
          Expanded(
            child: SingleChildScrollView(
              physics: BouncingScrollPhysics(),
              child: child,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _nextPage,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6366F1),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text(
                "Continue",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectionStep(
    String title,
    String subtitle,
    List<String> opts,
    Function(String) onSelect,
  ) {
    return _buildBaseStep(
      title: title,
      subtitle: subtitle,
      child: ListView.builder(
        padding: EdgeInsets.zero,
        itemCount: opts.length,
        itemBuilder: (context, i) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  onSelect(opts[i]);
                  _nextPage();
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.05),
                        spreadRadius: 0,
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEEF2FF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          _getIconForOption(opts[i]),
                          color: const Color(0xFF6366F1),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          opts[i],
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: Colors.grey[400],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  IconData _getIconForOption(String option) {
    switch (option) {
      case "Lose Weight":
        return Icons.fitness_center;
      case "Build Muscle":
        return Icons.sports_gymnastics;
      case "Stay Fit":
        return Icons.directions_run;
      case "Beginner":
        return Icons.emoji_nature;
      case "Intermediate":
        return Icons.emoji_events;
      case "Pro":
        return Icons.military_tech;
      case "15 mins":
      case "30 mins":
      case "45 mins":
      case "60+ mins":
        return Icons.schedule;
      case "None":
        return Icons.check_circle;
      case "Knee Pain":
        return Icons.accessibility_new;
      case "Back Pain":
        return Icons.airline_seat_recline_normal;
      case "Shoulder":
        return Icons.accessibility;
      case "Classic":
        return Icons.restaurant;
      case "Vegan":
        return Icons.eco;
      case "Keto":
        return Icons.local_fire_department;
      case "Paleo":
        return Icons.agriculture;
      default:
        return Icons.help_outline;
    }
  }

  Widget _buildTextField(
    TextEditingController ctrl,
    String hint,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: ctrl,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: const Color(0xFF6366F1)),
          labelText: hint,
          labelStyle: TextStyle(color: Colors.grey[600]),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFF6366F1), width: 2),
          ),
        ),
      ),
    );
  }

  Widget _buildGenderBtn(String val) {
    bool isSelected = gender == val;
    return GestureDetector(
      onTap: () => setState(() => gender = val),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF6366F1) : Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: const Color(0xFF6366F1).withOpacity(0.3),
                spreadRadius: 0,
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Text(
          val,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF1F2937),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildAnalyzingScreen() {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF8F9FE), Color(0xFFEEF2FF)],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6366F1).withOpacity(0.2),
                      spreadRadius: 5,
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF6366F1),
                    strokeWidth: 3,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                "AI is analyzing your profile...",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                "Calculating BMI & Calorie goals",
                style: TextStyle(color: Color(0xFF6B7280), fontSize: 16),
              ),
              const SizedBox(height: 40),
              Container(
                width: 200,
                height: 6,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  color: Colors.grey[200],
                ),
                child: const LinearProgressIndicator(
                  value: null,
                  backgroundColor: Colors.transparent,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6366F1)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
