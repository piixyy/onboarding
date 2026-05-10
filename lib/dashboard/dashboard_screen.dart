import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/dashboard_styles.dart';
import 'package:onboarding/widgets/dashboard/health_card.dart';
import 'package:onboarding/widgets/dashboard/progress_ring.dart';
import 'package:onboarding/widgets/dashboard/medication_item.dart';
import 'package:onboarding/widgets/dashboard/today_activity_card.dart';
import 'package:onboarding/widgets/dashboard/section_title.dart';
import '../models/health_data.dart';
import 'profile_screen.dart';
import 'notifications_screen.dart';
import 'medications_screen.dart';
import 'activities_screen.dart'
    as activities; // Added alias to avoid naming conflict
import 'health_detail_screen.dart';
import 'medication_detail_screen.dart';
import 'progress_detail_screen.dart';
import 'weekly_analytics_screen.dart';
import 'package:fl_chart/fl_chart.dart';
import 'appointment_detail_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/simple_step_counter.dart';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import '../features/medicine_tracker/notifications/notification_manager.dart';
import 'activity_detail_screen.dart' as activity_detail; // Add this alias
// Keep other imports unchanged, including profile_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:onboarding/features/mood_tracker/screens/history_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  int waterMl = 0;
  final int dailyWaterGoal = 2000; // ml
  double caloriesBurned = 0;
  double distanceKm = 0;
  int todaySteps = 0;
  late StreamSubscription<int> _stepSub;
  String userBmi = "--";
  String bmiCategory = "Unknown";
  Color bmiColor = Colors.orangeAccent;

  String userName = 'User';

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  int _currentIndex = 0;

  double stepGoal = 10000;
  double waterGoal = 3.0;
  double calorieGoal = 500;
  double distanceGoal = 5.0;

 Future<void> _loadWater() async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  // Get today's date string (matching your DetailScreen format)
  String todayId = DateTime.now().toIso8601String().split('T')[0];

  try {
    // 1. Try to get the latest data from Firestore
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('daily_stats')
        .doc(todayId)
        .get();

    if (doc.exists && doc.data() != null) {
      double liters = double.tryParse(doc.data()!['water']?.toString() ?? '0') ?? 0.0;
      
      setState(() {
        waterMl = (liters * 1000).toInt(); // Convert liters back to ml for your variable
      });

      // 2. Optional: Sync this back to SharedPreferences for offline use
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('water_today', waterMl);
    }
  } catch (e) {
    debugPrint("Error loading water: $e");
    // Fallback to local storage if internet fails
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      waterMl = prefs.getInt('water_today') ?? 0;
    });
  }
}

  

  List<HealthData> getHealthData() {
  return [
    HealthData(
      title: 'Steps',
      value: todaySteps.toString(),
      unit: 'steps',
      icon: Icons.directions_walk,
      iconColor: DashboardStyles.primaryBlue,
      progress: (todaySteps / stepGoal).clamp(0.0, 1.0),
    ),
    HealthData(
      title: 'Calories',
      value: caloriesBurned.toStringAsFixed(0),
      unit: 'kcal',
      icon: Icons.local_fire_department,
      iconColor: DashboardStyles.primaryGreen,
      progress: (caloriesBurned / calorieGoal).clamp(0.0, 1.0),
    ),
    HealthData(
      title: 'Water',
      value: (waterMl / 1000).toStringAsFixed(1),
      unit: 'liters',
      icon: Icons.water_drop,
      iconColor: DashboardStyles.primaryBlue,
      progress: ((waterMl / 1000) / waterGoal).clamp(0.0, 1.0),
    ),
    HealthData(
      title: 'Sleep',
      value: '7.5',
      unit: 'hours',
      icon: Icons.bedtime,
      iconColor: DashboardStyles.primaryPurple,
      progress: 0.94,
    ),
  ];
}

  final List<Medication> _medications = [
    Medication(name: 'Vitamin D', dosage: '1000 IU', time: '8:00 AM'),
    Medication(name: 'Omega-3', dosage: '500mg', time: '12:00 PM'),
    Medication(name: 'Probiotics', dosage: '1 capsule', time: '6:00 PM'),
  ];

  final List<Activity> _activities = [
    Activity(
      name: 'Yoga Session',
      time: '7:00 AM',
      icon: Icons.self_improvement,
      iconColor: DashboardStyles.primaryPurple,
    ),
    Activity(
      name: 'Stretch Reminder',
      time: '10:30 AM',
      icon: Icons.accessibility_new,
      iconColor: DashboardStyles.primaryBlue,
    ),
    Activity(
      name: 'Custom Goal',
      time: '5:00 PM',
      icon: Icons.flag,
      iconColor: DashboardStyles.primaryGreen,
    ),
  ];

  final List<String> _healthBanners = [
    'Stay hydrated! Drink at least 8 glasses of water today.',
    'Remember to take a break from sitting every hour.',
    'A balanced diet is key to good health.',
  ];

  @override
  void initState() {
    super.initState();

    _loadGoals();

    _initNotifications();

    // 🔥 GET USER NAME FROM FIREBASE
    final user = FirebaseAuth.instance.currentUser;
    userName = user?.displayName ?? 'User';

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeIn));

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));

    _fadeController.forward();
    _slideController.forward();

    // 🔴 START LISTENING TO STEPS
    todaySteps = SimpleStepCounter().steps;

    _stepSub = SimpleStepCounter().stepStream.listen((steps) {
      setState(() {
        todaySteps = steps;
        caloriesBurned = steps * 0.04;
        distanceKm = steps * 0.000762;
      });

      _saveTodayHealth(steps);
    });

    _loadWater();
    _loadUserData();
  }

  Future<void> _initNotifications() async {
    await NotificationManager().requestPermission();
  }

  @override
  void dispose() {
    _stepSub.cancel();
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DashboardStyles.backgroundColor,
      body: AnimatedBuilder(
        animation: _fadeAnimation,
        builder: (context, child) {
          return FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: SafeArea(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: DashboardStyles.defaultPadding),
                      _buildHealthSummaryCards(),
                      const SizedBox(height: DashboardStyles.defaultPadding),
                      _buildAnimatedSliders(),
                      const SizedBox(height: DashboardStyles.defaultPadding),
                      _buildSleepAndMood(),
                      const SizedBox(height: DashboardStyles.defaultPadding),
                      _buildDailyProgressRings(),
                      const SizedBox(height: DashboardStyles.defaultPadding),
                      _buildWeeklyAnalytics(),
                      const SizedBox(height: DashboardStyles.defaultPadding),
                      _buildTodaysMedications(),
                      const SizedBox(height: DashboardStyles.defaultPadding),
                      _buildTodaysActivities(),
                      const SizedBox(height: DashboardStyles.defaultPadding),
                      _buildNextAppointment(),
                      const SizedBox(
                        height: 100,
                      ), // Bottom padding for bottom nav
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

Widget _buildHeader() {
  return Padding(
    padding: const EdgeInsets.all(DashboardStyles.defaultPadding),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // 👈 LEFT SIDE: Wrap this in Expanded to prevent the 52px overflow
        Expanded(
          child: Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
                child: Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color: DashboardStyles.primaryBlue.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person, size: 24, color: DashboardStyles.primaryBlue),
                ),
              ),
              const SizedBox(width: 12),
              // Wrap the Column in Flexible to handle very long names
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min, // Keep it compact
                  children: [
                    Text(
                      "Hello, $userName 👋", 
                      style: DashboardStyles.greetingTextStyle,
                      overflow: TextOverflow.ellipsis, // Adds "..." if name is too long
                    ),
                    Text(
                      "Lets take care of health", // Shortened slightly for space
                      style: DashboardStyles.cardSubtitleTextStyle.copyWith(fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 8), // Buffer space between text and buttons

        // 🔔 RIGHT SIDE: Testing Tools (These stay fixed size)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen())),
              child: _buildHeaderButton(Icons.notifications, DashboardStyles.primaryPurple),
            ),
          ],
        ),
      ],
    ),
  );
}

Widget _buildHeaderButton(IconData icon, Color color) {
  return Container(
    width: 44, height: 44,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.2),
      shape: BoxShape.circle,
    ),
    child: Icon(icon, size: 24, color: color),
  );
}

  Widget _buildHealthSummaryCards() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: DashboardStyles.defaultPadding,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // LEFT COLUMN: Steps and BMI
          Expanded(
            flex: 1,
            child: Column(
              children: [
                HealthCard(
                  title: 'Steps',
                  value: '$todaySteps / 10000',
                  unit: 'steps',
                  icon: Icons.directions_walk,
                  iconColor: DashboardStyles.primaryBlue,
                  height: 180, // Taller card for steps
                  onTap: () {
                    HapticFeedback.lightImpact();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => HealthDetailScreen(
                          healthData: HealthData(
                            title: 'Steps',
                            value: todaySteps.toString(),
                            unit: 'steps',
                            icon: Icons.directions_walk,
                            iconColor: DashboardStyles.primaryBlue,
                            progress: (todaySteps / 10000).clamp(0.0, 1.0),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: DashboardStyles.defaultPadding),
                HealthCard(
                  title: 'BMI',
                  value: userBmi,
                  unit: bmiCategory,
                  iconColor: bmiColor,
                  icon: Icons.monitor_weight_outlined,
                  height: 110, // Shorter card for BMI
                  onTap: () {
                    // Optional: Show BMI Info
                  },
                ),
              ],
            ),
          ),

          const SizedBox(width: DashboardStyles.defaultPadding),

          // RIGHT COLUMN: Water, Calories, Distance
          Expanded(
            flex: 1,
            child: Column(
              children: [
               HealthCard(
  title: 'Water',
  value: (waterMl / 1000).toStringAsFixed(1),
  unit: 'liters',
  icon: Icons.water_drop,
  iconColor: DashboardStyles.primaryBlue,
 onTap: () async { // Added async
  await Navigator.push( // Added await
    context,
    MaterialPageRoute(
      builder: (context) => HealthDetailScreen(
        healthData: HealthData(
          title: 'Water',
          value: (waterMl / 1000).toStringAsFixed(1),
          unit: 'liters',
          icon: Icons.water_drop,
          iconColor: DashboardStyles.primaryBlue,
          progress: (waterMl / dailyWaterGoal).clamp(0.0, 1.0).toDouble(),
        ),
      ),
    ),
  );
  
  // This runs when you come back!
  _loadWater(); 
},
),
                const SizedBox(height: DashboardStyles.defaultPadding),
                HealthCard(
                  title: 'Calories',
                  value: caloriesBurned.toStringAsFixed(0),
                  unit: 'kcal',
                  icon: Icons.local_fire_department,
                  iconColor: DashboardStyles.primaryGreen,
                  onTap: () {
                    // Calories navigation
                  },
                ),
                const SizedBox(height: DashboardStyles.defaultPadding),
                HealthCard(
                  title: 'Distance',
                  value: distanceKm.toStringAsFixed(2),
                  unit: 'km',
                  icon: Icons.route,
                  iconColor: DashboardStyles.primaryPurple,
                  onTap: () {
                    HapticFeedback.lightImpact();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _loadGoals() async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  final doc = await FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .get();

  if (doc.exists) {
    setState(() {
      stepGoal = double.tryParse(doc['step_goal']?.toString() ?? '10000') ?? 10000;
      waterGoal = double.tryParse(doc['water_goal']?.toString() ?? '3') ?? 3;
      calorieGoal = double.tryParse(doc['calorie_goal']?.toString() ?? '500') ?? 500;
      distanceGoal = double.tryParse(doc['distance_goal']?.toString() ?? '5') ?? 5;
    });
  }
}

  Future<void> _loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        DocumentSnapshot doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (doc.exists) {
          final data = doc.data() as Map<String, dynamic>?;
          setState(() {
            userBmi = data?['bmi'] ?? "--";

            // Calculate Category
            double val = double.tryParse(userBmi) ?? 0.0;
            if (val == 0) {
              bmiCategory = "No Data";
            } else if (val < 18.5)
              bmiCategory = "Underweight";
            else if (val < 25)
              bmiCategory = "Healthy";
            else if (val < 30)
              bmiCategory = "Overweight";
            else
              bmiCategory = "Obese";

           // Add this variable at the top of your State class

            // Inside your setState in _loadUserData:
            if (val == 0) {
              bmiCategory = "No Data";
              bmiColor = Colors.grey;
            } else if (val < 18.5) {
              bmiCategory = "Underweight";
              bmiColor = Colors.blue;
            } else if (val < 25) {
              bmiCategory = "Healthy";
              bmiColor = Colors.green;
            } else if (val < 30) {
              bmiCategory = "Overweight";
              bmiColor = Colors.orange;
            } else {
              bmiCategory = "Obese";
              bmiColor = Colors.red;
            }
          });
        }
      } catch (e) {
        debugPrint("Error loading BMI: $e");
      }
    }
  }

  Widget _buildAnimatedSliders() {
  return _buildSliderBanner(
    _healthBanners,
    'Health Tips',
    height: 180, // increase this value to make banner bigger
  );
}

  

  Widget _buildSliderBanner(List<String> items, String title, {double height = 150}) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: DashboardStyles.defaultPadding,
      ),
      height: 120,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4.0, bottom: 12.0),
            child: Text(title, style: DashboardStyles.sectionTitleTextStyle),
          ),
          Expanded(
            child: PageView.builder(
              itemCount: items.length,
              controller: PageController(viewportFraction: 0.9),
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(items[index])));
                  },
                  child: Container(
                    margin: const EdgeInsets.only(
                      right: DashboardStyles.smallPadding,
                    ),
                    padding: const EdgeInsets.all(
                      DashboardStyles.defaultPadding,
                    ),
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 252, 209, 209),
                      borderRadius: BorderRadius.circular(
                        DashboardStyles.cardBorderRadius,
                      ),
                      boxShadow: DashboardStyles.cardShadow,
                    ),
                    child: Center(
                      child: Text(
                        items[index],
                        style: DashboardStyles.cardSubtitleTextStyle.copyWith(
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSleepAndMood() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: DashboardStyles.defaultPadding,
      ),
      child: Row(
        children: [
          Expanded(
            child: HealthCard(
              title: getHealthData()[3].title,
              value: getHealthData()[3].value,
              unit: getHealthData()[3].unit,
              icon: getHealthData()[3].icon,
              iconColor: getHealthData()[3].iconColor,
              onTap: () {
                HapticFeedback.lightImpact();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        HealthDetailScreen(healthData: getHealthData()[3]),
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: DashboardStyles.defaultPadding),
          Expanded(
            child: HealthCard(
              title: 'Mood',
              value: 'Good',
              unit: '',
              icon: Icons.sentiment_satisfied_alt,
              iconColor: Colors.amber,
              onTap: () {
                HapticFeedback.lightImpact();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HistoryScreen(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyProgressRings() {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: DashboardStyles.defaultPadding,
      ),
      padding: const EdgeInsets.all(DashboardStyles.defaultPadding),
      decoration: BoxDecoration(
        color: DashboardStyles.cardColor,
        borderRadius: BorderRadius.circular(DashboardStyles.cardBorderRadius),
        boxShadow: DashboardStyles.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Daily Progress', style: DashboardStyles.sectionTitleTextStyle),
          const SizedBox(height: DashboardStyles.defaultPadding),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // STEPS
              ProgressRing(
                title: 'Steps',
                value: todaySteps.toString(),
                unit: 'steps',
                progress: (todaySteps / 10000).clamp(0.0, 1.0),
                color: DashboardStyles.primaryBlue,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProgressDetailScreen(
                        title: 'Steps',
                        value: todaySteps.toString(),
                        unit: 'steps',
                        progress: (todaySteps / 10000).clamp(0.0, 1.0),
                        color: DashboardStyles.primaryBlue,
                      ),
                    ),
                  );
                },
              ),

              // WATER
              ProgressRing(
                title: 'Water',
                value: (waterMl / 1000).toStringAsFixed(1),
                unit: 'liters',
                progress: (waterMl / dailyWaterGoal).clamp(0.0, 1.0),
                color: DashboardStyles.primaryGreen,
                onTap: () {},
              ),

              // SLEEP (static for now – OK)
              ProgressRing(
                title: 'Sleep',
                value: '7.5',
                unit: 'hours',
                progress: 0.94,
                color: DashboardStyles.primaryPurple,
                onTap: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyAnalytics() {
  return Container(
    margin: const EdgeInsets.symmetric(
      horizontal: DashboardStyles.defaultPadding,
    ),
    padding: const EdgeInsets.all(DashboardStyles.defaultPadding),
    decoration: BoxDecoration(
      color: DashboardStyles.cardColor,
      borderRadius: BorderRadius.circular(
        DashboardStyles.cardBorderRadius,
      ),
      boxShadow: DashboardStyles.cardShadow,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Weekly Analytics',
              style: DashboardStyles.sectionTitleTextStyle,
            ),
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const WeeklyAnalyticsScreen(),
                  ),
                );
              },
              child: Text(
                'View All',
                style: DashboardStyles.cardSubtitleTextStyle.copyWith(
                  color: DashboardStyles.primaryBlue,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: DashboardStyles.defaultPadding),

        /// Chart Container
        Container(
          height: 150,
          width: double.infinity,
          decoration: BoxDecoration(
            color: DashboardStyles.backgroundColor,
            borderRadius: BorderRadius.circular(
              DashboardStyles.cardBorderRadius,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: true),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        switch (value.toInt()) {
                          case 0:
                            return const Text('M');
                          case 1:
                            return const Text('T');
                          case 2:
                            return const Text('W');
                          case 3:
                            return const Text('T');
                          case 4:
                            return const Text('F');
                          case 5:
                            return const Text('S');
                          case 6:
                            return const Text('S');
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: true),
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    isCurved: true,
                    barWidth: 3,
                    dotData: FlDotData(show: true),
                    spots: const [
                      FlSpot(0, 2),
                      FlSpot(1, 3),
                      FlSpot(2, 5),
                      FlSpot(3, 4),
                      FlSpot(4, 6),
                      FlSpot(5, 3),
                      FlSpot(6, 4),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

  Widget _buildTodaysMedications() {
    return Column(
      children: [
        SectionTitle(
          title: "Today's Medications",
          onViewAll: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const MedicationsScreen(),
              ),
            );
          },
        ),
        ...List.generate(
          _medications.length,
          (index) => MedicationItem(
            medication: _medications[index],
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      MedicationDetailScreen(medication: _medications[index]),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTodaysActivities() {
    return Column(
      children: [
        SectionTitle(
          title: "Today's Activities",
          onViewAll: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const activities.ActivitiesScreen(),
              ),
            );
          },
        ),
        ...List.generate(
          _activities.length,
          (index) => TodayActivityCard(
            activity: _activities[index],
            // Inside _buildTodaysActivities
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => activity_detail.ActivityDetailScreen(
                    activity: _activities[index],
                  ), // Use the ORIGINAL one
                ),
              );
            },
          ),
        ),
      ],
    );
  }

 

  Widget _buildNextAppointment() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: DashboardStyles.defaultPadding,
      ),
      child: HealthCard(
        title: 'Next Appointment',
        value: 'Dr. Smith',
        unit: 'Tomorrow, 10:00 AM',
        icon: Icons.calendar_today,
        iconColor: DashboardStyles.primaryBlue,
        onTap: () {
          HapticFeedback.lightImpact();
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AppointmentDetailScreen(),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      margin: const EdgeInsets.all(DashboardStyles.defaultPadding),
      height: 70,
      decoration: BoxDecoration(
        color: DashboardStyles.cardColor,
        borderRadius: BorderRadius.circular(
          DashboardStyles.bottomNavBorderRadius,
        ),
        boxShadow: DashboardStyles.cardShadow,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(Icons.home, 'Home', 0),
          _buildNavItem(Icons.medication, 'Fitness', 1),
          _buildNavItem(Icons.fitness_center, 'Care', 2),
          _buildNavItem(Icons.person, 'Profile', 3),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isSelected = _currentIndex == index;
    final color = isSelected
        ? DashboardStyles.primaryBlue
        : DashboardStyles.textSecondary;

    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
        HapticFeedback.lightImpact();

        // Handle navigation
        switch (index) {
          case 0: // Home - Already on dashboard
            break;
          case 1: // Medications
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const MedicationsScreen(),
              ),
            );
            break;
          case 2: // Activities
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const activities.ActivitiesScreen(),
              ),
            );
            break;
          case 3: // Profile
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfileScreen()),
            );
            break;
        }
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _saveTodayHealth(int steps) async {
  final prefs = await SharedPreferences.getInstance();
  final today = DateTime.now();
  final key =
      '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

  await prefs.setInt('steps_$key', steps);
  await prefs.setDouble('calories_$key', steps * 0.04);
  await prefs.setDouble('distance_$key', steps * 0.000762);
}


