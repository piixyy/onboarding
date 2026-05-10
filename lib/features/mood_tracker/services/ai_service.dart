import 'dart:convert';
import 'package:http/http.dart' as http;

class AIService {
  static const String _apiKey = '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';
  static const String _baseUrl = 'https://api.groq.com/openai/v1/chat/completions';

  Future<Map<String, dynamic>> getRecommendation(String mood, String thoughts) async {
    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          "model": "llama-3.3-70b-versatile",
          "messages": [
            {
              "role": "system",
              "content": """You are an empathetic mood tracker assistant. 
              Based on the user's mood and thoughts, provide:
              1. A brief, 1-sentence empathetic insight.
              2. Exactly 3 short activity recommendations (max 5 words each).
              
              Format your response EXACTLY like this:
              Insight: [Your insight here]
              Activities: Activity 1, Activity 2, Activity 3"""
            },
            {
              "role": "user",
              "content": "I am feeling $mood. My thoughts: $thoughts"
            }
          ],
          "temperature": 0.6,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        String content = data['choices'][0]['message']['content'];
        
        // --- PARSING LOGIC ---
        // We split the AI text into the Insight part and the Activities part
        List<String> parts = content.split("Activities:");
        String insight = parts[0].replaceAll("Insight:", "").trim();
        
        List<String> activities = [];
        if (parts.length > 1) {
          activities = parts[1].split(",").map((e) => e.trim()).toList();
        }

        // Ensure we always have 3 activities for the UI
        while (activities.length < 3) {
          activities.add("Take a deep breath");
        }

        // SUCCESS: Returning a Map
        return {
          "insight": insight,
          "activities": activities.take(3).toList(),
        };
      } else {
        // ERROR: Returning a Map fallback
        return {
          "insight": "Focus on your breathing and stay present.",
          "activities": ["Deep breathing", "Stretch", "Drink water"]
        };
      }
    } catch (e) {
      // NETWORK ERROR: Returning a Map fallback
      return {
        "insight": "Take a deep breath. You've got this.",
        "activities": ["Rest", "Hydrate", "Short walk"]
      };
    }
  }

  Future<void> debugModels() async {
    print("Testing Groq Connection...");
    // FIX: debugModels now expects a Map, not a String
    final testResult = await getRecommendation("Happy", "I'm testing my new app!");
    if (testResult["insight"] != "Take a deep breath. You've got this.") {
      print("✅ Groq Connection Success! Insight: ${testResult["insight"]}");
    } else {
      print("❌ Groq Connection Failed or returned fallback.");
    }
  }
}