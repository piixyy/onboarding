import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:onboarding/features/ai_diet/models/user_model.dart';

class FirebaseService {
  static Future<UserModel?> getUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;

    final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    if (!doc.exists) return null;

    final data = doc.data()!;
    final prefs = data['preferences'] as Map<String, dynamic>? ?? {};

    return UserModel(
      age: data['age']?.toString() ?? '',
      gender: data['gender']?.toString() ?? '',
      height: data['height']?.toString() ?? '',
      weight: data['weight']?.toString() ?? '',
      bmiValue: data['bmi']?.toString() ?? '0.0',
      goal: prefs['goal']?.toString() ?? '',
      fitnessLevel: prefs['fitnessLevel']?.toString() ?? '',
      dietType: prefs['dietType']?.toString() ?? '',
      allergies: List<String>.from(prefs['allergies'] ?? []),
    );
  }
}