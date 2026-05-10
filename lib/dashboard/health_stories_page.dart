import 'package:flutter/material.dart';

class HealthStoriesPage extends StatelessWidget {
  HealthStoriesPage({super.key});

  final List<Map<String, String>> stories = [
    {
      "title": "From Lazy to Fit",
      "story":
          "Rohit started walking 20 minutes daily and lost 8kg in 3 months."
    },
    {
      "title": "Water Changed Everything",
      "story":
          "Sneha started drinking 2L water daily and her skin and energy improved."
    },
    {
      "title": "Sleep Fixed My Mood",
      "story":
          "Getting 7 hours sleep reduced stress and improved focus."
    },
    {
      "title": "Small Habits Big Change",
      "story":
          "Eating fruits daily improved immunity and digestion."
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Health Stories"),
      ),
      body: ListView.builder(
        itemCount: stories.length,
        itemBuilder: (context, index) {
          return Card(
            margin: EdgeInsets.all(12),
            child: ListTile(
              title: Text(
                stories[index]["title"]!,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(stories[index]["story"]!),
            ),
          );
        },
      ),
    );
  }
}