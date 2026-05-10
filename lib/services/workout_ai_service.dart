import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class WorkoutAIService {
  // NOTE: Keep your API key safe!
  final String apiKey = dotenv.env['GROQ_API_KEY'] ?? '';

 Future<Map<String, dynamic>> getAIWorkout(
    Map<String, dynamic> userData, // Pass the whole User Doc here
    String category,
  ) async {
    // 1. Fetching the "Signup" fields directly from the root of the document
    final age = userData['age']?.toString() ?? '25'; 
    final gender = userData['gender'] ?? 'Not specified';
    final height = userData['height']?.toString() ?? '170';
    final weight = userData['weight']?.toString() ?? '60';

    // 2. Fetching the "Onboarding/Preference" fields
    final prefs = userData['preferences'] ?? {};
    final goal = prefs['goal'] ?? 'General Fitness';
    final level = prefs['fitnessLevel'] ?? 'Beginner';
    final focus = (prefs['focusAreas'] as List?)?.join(', ') ?? 'Full Body';
    final equip = (prefs['equipment'] as List?)?.join(', ') ?? 'No equipment';
    final time = prefs['preferredDuration'] ?? '20 mins';
    final limits = prefs['limitations'] ?? 'None';

    // ... (rest of your http.post logic)

    print("DEBUG: Sending to AI -> Goal: $goal, Category: $category");

    try {
      final response = await http.post(
        Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          "model": "llama-3.3-70b-versatile",
          "messages": [
            {
              "role": "system",
              "content":
                  "You are Anya's personal AI Fitness Coach. You respond ONLY in valid JSON format. Do not include any prose or conversational text outside the JSON.",
            },
            {
              "role": "user",
              "content":
                  """
  Generate a professional $category workout plan.
  
  USER PERSONA:
  - Bio: $gender, $age years old.
  - Physicals: $height cm, $weight kg.
  - Fitness Level: $level
  - Primary Goal: $goal
  
  WORKOUT CONSTRAINTS:
  - Focus Areas: $focus
  - Available Equipment: $equip
  - Time Limit: $time
  - Medical/Physical Limits: $limits

  CRITICAL INSTRUCTIONS:
  1. Safety First: Since the user is $age years old and has $limits, ensure all exercises are biomechanically safe.
  2. Intensity: Adjust the volume based on the weight ($weight kg) and fitness level ($level).
  3. Format: Return exactly this JSON structure...
  
  {
    "title": "String",
    "totalDuration": "$time",
    "exerciseCount": 8,
    "difficulty": "$level",
    "coachNote": "Personalized advice mentioning her $goal and how to protect her $limits.",
    "exercises": [ ... ]
  }
""",
            },
          ],
          // Groq supports JSON mode with this flag
          "response_format": {"type": "json_object"},
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> decoded = jsonDecode(response.body);
        final String content = decoded['choices'][0]['message']['content'];
        return jsonDecode(content);
      } else {
        // This will now print the actual error message from Groq
        print("Groq Error Response: ${response.body}");
        throw Exception("Failed to reach AI: ${response.statusCode}");
      }
    } catch (e) {
      print("AI Error: $e");
      return {};
    }
  }

  Future<void> triggerWorkoutGeneration(
    Map<String, dynamic> prefs,
    String userId,
  ) async {
    try {
      final aiResult = await getAIWorkout(prefs, "General");

      if (aiResult.isNotEmpty) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .collection('current_library')
            .doc('today')
            .set({
              ...aiResult,
              'category': 'General',
              'generatedAt': FieldValue.serverTimestamp(),
            });
        print("✅ Workout saved successfully!");
      }
    } catch (e) {
      print("❌ Error generating and saving workout: $e");
    }
  }
}
