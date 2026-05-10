import 'dart:convert'; // Fixes jsonEncode / jsonDecode errors
import 'package:shared_preferences/shared_preferences.dart'; // Fixes SharedPreferences error

class StorageService {
  
  // Method to save a meal to a specific day
  // Note: We use 'static' so we can call it as StorageService.saveMealToDay(...)
  static Future<void> saveMealToDay(String day, Map<String, dynamic> meal) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // 1. Get current list for that day from storage
      List<String> currentMeals = prefs.getStringList('plan_$day') ?? [];
      
      // 2. Convert the meal Map to a String and add it to the list
      currentMeals.add(jsonEncode(meal));
      
      // 3. Save the updated list back to storage
      await prefs.setStringList('plan_$day', currentMeals);
      
      print("Saved to $day: ${meal['name']}");
    } catch (e) {
      print("Error saving meal: $e");
    }
  }

  // Optional: Add a method to clear the week if needed
  static Future<void> clearPlan() async {
    final prefs = await SharedPreferences.getInstance();
    final days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
    for (String day in days) {
      await prefs.remove('plan_$day');
    }
  }
}