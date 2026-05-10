import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AIService {
  final String apiKey = dotenv.env['GROQ_API_KEY'] ?? '';

  Future<Map<String, dynamic>> generateWorkout(Map<String, dynamic> userPrefs, String category) async {
    final response = await http.post(
      Uri.parse('https://api.groq.com/openai/v1/chat/completions'), // Example for Groq
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        "model": "llama-3.3-70b-versatile", // Or your preferred model
        "messages": [
          {
            "role": "system",
            "content": "You are an elite fitness coach. Return ONLY a JSON object for a $category workout."
          },
          {
            "role": "user",
            "content": "User: Age ${userPrefs['age']}, Goal: ${userPrefs['goal']}, Focus: ${userPrefs['focusAreas']}. Include a title, duration, instructions, a 'coachNote' mentioning her name Anya, and a real YouTube search link."
          }
        ],
        "response_format": { "type": "json_object" }
      }),
    );

    return jsonDecode(response.body);
  }
}