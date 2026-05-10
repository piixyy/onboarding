import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _key = 'mood_logs';

  Future<void> saveEntry({
    required String mood, 
    required String thoughts, 
    required String insight, 
    required List<String> activities
  }) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> existingLogs = prefs.getStringList(_key) ?? [];

    Map<String, dynamic> newEntry = {
      'mood': mood,
      'thoughts': thoughts,
      'insight': insight,
      'activities': activities, // Saving the list directly
      'date': DateTime.now().toIso8601String(),
    };

    existingLogs.add(jsonEncode(newEntry));
    await prefs.setStringList(_key, existingLogs);
  }

  Future<List<Map<String, dynamic>>> getEntries() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> jsonLogs = prefs.getStringList(_key) ?? [];
    
    // Return logs with the newest first
    return jsonLogs.map((log) => jsonDecode(log) as Map<String, dynamic>).toList().reversed.toList();
  }
}