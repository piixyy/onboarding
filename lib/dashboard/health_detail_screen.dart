import 'package:flutter/material.dart';
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/theme/dashboard_styles.dart';
import '../models/health_data.dart';
import '../services/simple_step_counter.dart';
import 'notification_service.dart';

class HealthDetailScreen extends StatefulWidget {
  final HealthData healthData;

  const HealthDetailScreen({super.key, required this.healthData});

  @override
  State<HealthDetailScreen> createState() => _HealthDetailScreenState();
}

class _HealthDetailScreenState extends State<HealthDetailScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _remindersEnabled = false;

  User? get user => _auth.currentUser;

  bool isSteps = false;

  int todaySteps = 0;
  int? _baseSteps;
  String? _savedDate;
  String todayTip = "";
  StreamSubscription<int>? _stepSub;

  String get todayId => DateTime.now().toIso8601String().split('T')[0];

  @override
  void initState() {
    super.initState();
    todayTip = (healthTips..shuffle()).first;
    isSteps = widget.healthData.title == 'Steps';
    _loadReminderStatus();
    _askForPermissions();

    if (isSteps) {
      _initStepTracking();
    }
  }

  Future<void> _askForPermissions() async {
    // We call the service instead of local variable _notifications
    await NotificationService().requestPermissions();
  }

  Future<void> _loadReminderStatus() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _remindersEnabled = prefs.getBool('reminders_enabled') ?? false;
    });
  }

  // 2. Fixed async gaps and logic
  Future<void> _toggleReminders(bool value) async {
    final prefs = await SharedPreferences.getInstance();

    setState(() => _remindersEnabled = value);
    await prefs.setBool('reminders_enabled', value);

    if (value) {
      await NotificationService().scheduleHealthReminderLoop();
      // "Mounted" check prevents crashes if user leaves the screen quickly
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Reminders set for every 2 hours!")),
      );
    } else {
      await NotificationService().cancelAll();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Reminders turned off.")));
    }
  }

  // ================= STEP LOGIC FIX =================

  Future<void> _initStepTracking() async {
    final prefs = await SharedPreferences.getInstance();
    String today = todayId;

    int currentSensorSteps = SimpleStepCounter().steps;

    _savedDate = prefs.getString('steps_date');
    _baseSteps = prefs.getInt('base_steps');

    // New Day → Reset Base
    if (_savedDate != today || _baseSteps == null) {
      _baseSteps = currentSensorSteps;
      await prefs.setString('steps_date', today);
      await prefs.setInt('base_steps', _baseSteps!);
    }

    setState(() {
      todaySteps = currentSensorSteps - _baseSteps!;
      if (todaySteps < 0) todaySteps = 0;
    });

    _syncStepsToFirebase(todaySteps);

    _stepSub = SimpleStepCounter().stepStream.listen((steps) async {
      if (!mounted) return;

      int calculatedSteps = steps - _baseSteps!;
      if (calculatedSteps < 0) calculatedSteps = 0;

      setState(() {
        todaySteps = calculatedSteps;
      });

      await _syncStepsToFirebase(todaySteps);
    });
  }

  // ================= FIREBASE SYNC =================

  Future<void> _syncStepsToFirebase(int steps) async {
    if (user == null) return;

    await _firestore
        .collection('users')
        .doc(user!.uid)
        .collection('daily_stats')
        .doc(todayId)
        .set({
          'steps': steps,
          'date': Timestamp.now(),
          'date_string': todayId,
          'last_updated': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
  }

  // ================= WATER =================

  Future<void> _incrementWater(int amountMl) async {
  if (user == null) return;

  double litersToAdd = amountMl / 1000.0;
  String today = todayId;

  // 1. Update Firebase using increment (Best Practice)
  await _firestore
      .collection('users')
      .doc(user!.uid)
      .collection('daily_stats')
      .doc(today)
      .set({
    'water': FieldValue.increment(litersToAdd),
    'date_string': today,
    'last_updated': FieldValue.serverTimestamp(),
  }, SetOptions(merge: true));

  // 2. Update SharedPreferences so Dashboard sees it
  final prefs = await SharedPreferences.getInstance();
  // Note: We use 'water_today' to match your Dashboard's _loadWater function
  int currentMl = prefs.getInt('water_today') ?? 0;
  await prefs.setInt('water_today', currentMl + amountMl);

  HapticFeedback.mediumImpact();
}

  @override
  void dispose() {
    _stepSub?.cancel();
    super.dispose();
  }

  final List<String> healthTips = [
    "💧 Stay hydrated! Drink at least 8 glasses of water.",
    "🚶 Walk at least 30 minutes daily.",
    "🥗 Eat more fruits and vegetables.",
    "😴 Get 7–8 hours of sleep.",
    "🧘 Take short breaks to reduce stress.",
    "🏃 Stretch your body every morning.",
  ];

  // ================= UI =================

  Widget buildHealthTips() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)],
      ),
      child: Text(
        todayTip,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: user == null
          ? null
          : _firestore
                .collection('users')
                .doc(user!.uid)
                .collection('daily_stats')
                .doc(todayId)
                .snapshots(),
      builder: (context, snapshot) {
        Map<String, dynamic> data =
            snapshot.data?.data() as Map<String, dynamic>? ?? {};

        double waterLiters =
            double.tryParse(data['water']?.toString() ?? '0') ?? 0.0;
        int firebaseSteps = data['steps'] ?? 0;

        String displayValue = isSteps
            ? firebaseSteps.toString()
            : waterLiters.toStringAsFixed(1);

        double progress = 0;

        if (isSteps) {
          progress = (firebaseSteps / 8000).clamp(0.0, 1.0);
        } else {
          progress = (waterLiters / 3.0).clamp(0.0, 1.0);
        }

        return Scaffold(
          backgroundColor: DashboardStyles.backgroundColor,
          appBar: AppBar(
            backgroundColor: DashboardStyles.backgroundColor,
            elevation: 0,
            title: Text(
              widget.healthData.title,
              style: DashboardStyles.sectionTitleTextStyle,
            ),
            actions: [
              // Reminder only for Water screen
              if (!isSteps) ...[
                const Icon(
                  Icons.notifications_active_outlined,
                  size: 20,
                  color: Colors.grey,
                ),
                Switch(
                  value: _remindersEnabled,
                  onChanged: _toggleReminders,
                  activeThumbColor: Colors.orangeAccent,
                ),
                const SizedBox(width: 10),
              ],
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(DashboardStyles.defaultPadding),
            child: Column(
              children: [
                _buildMainCard(displayValue),

                // Water buttons only for water screen
                if (!isSteps) ...[
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildWaterButton("+250 ml", 250),
                      _buildWaterButton("+500 ml", 500),
                    ],
                  ),
                ],

                const SizedBox(height: 20),
                _buildProgressCard(progress),
                const SizedBox(height: 25),
                _buildWeeklyStats(),
                const SizedBox(height: 20),
                buildHealthTips(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMainCard(String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 253, 245, 219),
        borderRadius: BorderRadius.circular(DashboardStyles.cardBorderRadius),
        boxShadow: DashboardStyles.cardShadow,
      ),
      child: Column(
        children: [
          Icon(
            widget.healthData.icon,
            size: 48,
            color: widget.healthData.iconColor,
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
          ),
          Text(widget.healthData.unit),
        ],
      ),
    );
  }

  Widget _buildProgressCard(double progress) {
    return Container(
      padding: const EdgeInsets.all(DashboardStyles.defaultPadding),
      decoration: BoxDecoration(
        color: DashboardStyles.cardColor,
        borderRadius: BorderRadius.circular(DashboardStyles.cardBorderRadius),
        boxShadow: DashboardStyles.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Daily Goal Progress",
            style: DashboardStyles.sectionTitleTextStyle,
          ),
          const SizedBox(height: 10),

          LinearProgressIndicator(value: progress, minHeight: 10),

          const SizedBox(height: 6),

          Text("${(progress * 100).toInt()}% of daily goal"),
        ],
      ),
    );
  }

  Widget _buildWaterButton(String label, int ml) {
  return ElevatedButton(
    onPressed: () => _incrementWater(ml), // This calls the function below
    child: Text(label),
  );
}

  Widget _buildWeeklyStats() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: DashboardStyles.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: DashboardStyles.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Weekly ${widget.healthData.title} History",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          StreamBuilder<QuerySnapshot>(
            stream: _firestore
                .collection('users')
                .doc(user!.uid)
                .collection('daily_stats')
                .orderBy('date', descending: true)
                .limit(7)
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Text("No data yet");
              }

              return Column(
                children: snapshot.data!.docs.map((doc) {
                  var data = doc.data() as Map<String, dynamic>;
                  String date = data['date_string'] ?? "Unknown Date";

                  // Dynamic display logic
                  String historyValue = isSteps
                      ? "${data['steps'] ?? 0} steps"
                      : "${(data['water'] ?? 0).toStringAsFixed(1)} L";

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(date, style: const TextStyle(color: Colors.grey)),
                        Text(
                          historyValue,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
