import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class WeeklyPlannerScreen extends StatefulWidget {
  const WeeklyPlannerScreen({super.key});

  @override
  State<WeeklyPlannerScreen> createState() => _WeeklyPlannerScreenState();
}

class _WeeklyPlannerScreenState extends State<WeeklyPlannerScreen> {
  Map<String, List<dynamic>> weeklyPlan = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadWeeklyPlan();
  }

  Future<void> _loadWeeklyPlan() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> weekDays = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
    Map<String, List<dynamic>> tempPlan = {};

    for (String day in weekDays) {
      List<String>? savedMeals = prefs.getStringList('plan_$day');
      if (savedMeals != null) {
        tempPlan[day] = savedMeals.map((m) => jsonDecode(m)).toList();
      } else {
        tempPlan[day] = [];
      }
    }

    setState(() {
      weeklyPlan = tempPlan;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Weekly Plan", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      backgroundColor: const Color(0xFFF8F9FA),
      body: isLoading 
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: weeklyPlan.keys.length,
              itemBuilder: (context, index) {
                String day = weeklyPlan.keys.elementAt(index);
                List<dynamic> meals = weeklyPlan[day]!;

                return _buildDaySection(day, meals);
              },
            ),
    );
  }

  Widget _buildDaySection(String day, List<dynamic> meals) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(day, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green)),
        ),
        if (meals.isEmpty)
          const Padding(
            padding: EdgeInsets.only(left: 10, bottom: 20),
            child: Text("No meals planned yet.", style: TextStyle(color: Colors.grey)),
          )
        else
          ...meals.map((meal) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: ListTile(
                  leading: const Icon(Icons.restaurant_menu, color: Colors.orange),
                  title: Text(meal['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("${meal['type']} • ${meal['calories']} kcal"),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                    onPressed: () => _removeMeal(day, meal),
                  ),
                ),
              )),
        const Divider(),
      ],
    );
  }

  Future<void> _removeMeal(String day, dynamic mealToRemove) async {
    final prefs = await SharedPreferences.getInstance();
    List<dynamic> currentDayMeals = weeklyPlan[day]!;
    
    // Remove the meal
    currentDayMeals.removeWhere((m) => m['name'] == mealToRemove['name']);
    
    // Save back to SharedPreferences
    List<String> updatedList = currentDayMeals.map((m) => jsonEncode(m)).toList();
    await prefs.setStringList('plan_$day', updatedList);
    
    setState(() {}); // Refresh UI
  }
}