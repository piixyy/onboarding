import 'package:flutter/material.dart';
import 'package:onboarding/dashboard/health_stories_page.dart';

class QuoteBanner extends StatelessWidget {
  QuoteBanner({super.key});

  final List<String> healthQuotes = [
    "Take care of your body. It's the only place you have to live.",
    "Small healthy habits make big results.",
    "Drink water like it's your daily medicine.",
    "Sleep well, live well.",
    "Your health is your real wealth.",
  ];

  @override
  Widget build(BuildContext context) {
    healthQuotes.shuffle();
    String quote = healthQuotes.first;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => HealthStoriesPage(),
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.all(16),
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF4CAF50), Color(0xFF81C784)],
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          quote,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}