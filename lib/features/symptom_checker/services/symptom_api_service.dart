import 'dart:convert';
import 'package:http/http.dart' as http;

class SymptomApiService {
  static const String baseUrl = "https://symptom-checker-backend-n8x8.onrender.com";

  static Future<String> checkSymptoms(String text) async {
    final response = await http.post(
      Uri.parse('$baseUrl/check_symptoms'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'text': text}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['result'] ?? 'No result received';
    } else {
      throw Exception('Server error');
    }
  }
}
