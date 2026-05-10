class UserModel {
  final String age;
  final String gender;
  final String height;
  final String weight;
  final String bmiValue; // Renamed to avoid conflict with helper
  final String goal;
  final String fitnessLevel;
  final String dietType;
  final List<String> allergies;

  UserModel({
    required this.age,
    required this.gender,
    required this.height,
    required this.weight,
    required this.bmiValue,
    required this.goal,
    required this.fitnessLevel,
    required this.dietType,
    required this.allergies,
  });

  // Calculate BMI on the fly for the UI
  double get bmi {
    double w = double.tryParse(weight) ?? 0.0;
    double h = double.tryParse(height) ?? 0.0;
    if (h == 0) return 0.0;
    return w / ((h / 100) * (h / 100));
  }

  String toAIString() {
    return "User: $age yrs, $gender, $weight kg, $height cm. Goal: $goal. Diet: $dietType. Allergies: ${allergies.join(', ')}.";
  }
}