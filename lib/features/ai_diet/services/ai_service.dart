import 'package:groq_sdk/groq_sdk.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:onboarding/features/ai_diet/models/user_model.dart'; 
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AIService {
  // ⚠️ Heads up: I've kept your key here, but remember to move it to a .env file later!
  static final _apiKey = dotenv.env['GROQ_API_KEY1'] ?? '';
  final groq = Groq(_apiKey);

  Future<Map<String, dynamic>?> fetchDietPlan(UserModel user) async {
    final allergiesString = user.allergies.isNotEmpty ? user.allergies.join(", ") : "None";

    final prompt = """
Act as a professional nutritionist. Create a 1-day meal plan based on this profile:
- Profile: ${user.gender}, ${user.age} years old
- Stats: ${user.weight}kg, ${user.height}cm (BMI: ${user.bmi})
- Goal: ${user.goal}, Level: ${user.fitnessLevel}, Diet: ${user.dietType}
- STRICT Allergies: $allergiesString

Return STRICTLY JSON:
{
  "target_calories": 2400,
  "meals": [
    {"type": "Breakfast", "name": "Name", "calories": 450, "ingredients": [], "instructions": []}
  ]
}
""";

    try {
      final groqChat = groq.startNewChat('llama-3.3-70b-versatile');
      final (response, _) = await groqChat.sendMessage(prompt);
      final String text = response.choices.first.message; // Added .content

      final jsonRegex = RegExp(r'\{.*\}', dotAll: true);
      final match = jsonRegex.firstMatch(text);

      return match != null ? jsonDecode(match.group(0)!) : null;
    } catch (e) {
      debugPrint("Error fetching diet plan: $e");
      return null;
    }
  }

  // --- Method 2: Custom Recipe Generator (Returns Markdown Text) ---
  Future<String> generateCustomRecipe(String userRequest, UserModel user) async {
    try {
      final chat = groq.startNewChat('llama-3.3-70b-versatile');
      
      // The prompt we discussed for the Recipe Generator Screen
      String recipePrompt = """
Act as a professional chef and nutritionist. 
Based on the following user request: "$userRequest", 
generate a healthy recipe for a user who is ${user.gender}, ${user.age} years old, and has a goal of ${user.goal}.

The response must follow this structure:
1. Recipe Name
2. Prep Time & Cook Time
3. Calories per serving
4. Ingredients List (with measurements)
5. Step-by-step Cooking Instructions
6. Nutritional Benefits (briefly)

Format the output clearly using Markdown so it is easy to read.
""";

      final (response, _) = await chat.sendMessage(recipePrompt);

      return response.choices.first.message;
    } catch (e) {
      return "Sorry, I couldn't generate a recipe right now. Please check your internet connection.";
    }
  }

}
  