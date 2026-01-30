import 'package:flutter/material.dart';

class HealthData {
  final String title;
  final String value;
  final String unit;
  final IconData icon;
  final Color iconColor;
  final double? progress;
  
  HealthData({
    required this.title,
    required this.value,
    required this.unit,
    required this.icon,
    required this.iconColor,
    this.progress,
  });
}

class Medication {
  final String name;
  final String dosage;
  final String time;
  
  Medication({
    required this.name,
    required this.dosage,
    required this.time,
  });
}

class Activity {
  final String name;
  final String time;
  final IconData icon;
  final Color iconColor;
  
  Activity({
    required this.name,
    required this.time,
    required this.icon,
    required this.iconColor,
  });
}