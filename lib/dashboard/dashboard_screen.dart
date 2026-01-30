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
import 'activity_detail_screen.dart';
import 'progress_detail_screen.dart';
import 'weekly_analytics_screen.dart';
import 'mood_detail_screen.dart';
import 'appointment_detail_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/simple_step_counter.dart';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import '../features/medicine_tracker/notifications/NotificationManager.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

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

  String userName = 'User';

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  int _currentIndex = 0;

  Future<void> _loadWater() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      waterMl = prefs.getInt('water_today') ?? 0;
    });
  }

  Future<void> _saveWater() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('water_today', waterMl);
  }

  final List<HealthData> _healthData = [
    HealthData(
      title: 'Steps',
      value: '8,542',
      unit: 'steps',
      icon: Icons.directions_walk,
      iconColor: DashboardStyles.primaryBlue,
      progress: 0.85,
    ),
    HealthData(
      title: 'Calories',
      value: '1,842',
      unit: 'kcal',
      icon: Icons.local_fire_department,
      iconColor: DashboardStyles.primaryGreen,
      progress: 0.74,
    ),
    HealthData(
      title: 'Water',
      value: '1.8',
      unit: 'liters',
      icon: Icons.water_drop,
      iconColor: DashboardStyles.primaryBlue,
      progress: 0.72,
    ),
    HealthData(
      title: 'Sleep',
      value: '7.5',
      unit: 'hours',
      icon: Icons.bedtime,
      iconColor: DashboardStyles.primaryPurple,
      progress: 0.94,
    ),
    HealthData(
      title: 'Heart Rate',
      value: '72',
      unit: 'bpm',
      icon: Icons.favorite,
      iconColor: Colors.red,
    ),
    HealthData(
      title: 'Weight',
      value: '68.5',
      unit: 'kg',
      icon: Icons.monitor_weight,
      iconColor: DashboardStyles.primaryGreen,
    ),
  ];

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
    });

    _loadWater();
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
                      _buildMoodSnapshot(),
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
          // 👈 LEFT SIDE: Profile + Greeting
          Row(
            children: [
              // 👤 Profile Icon
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfileScreen()),
                  );
                },
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: DashboardStyles.primaryBlue.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person,
                    size: 24,
                    color: DashboardStyles.primaryBlue,
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // 👋 Greeting Text
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Hello, $userName 👋",
                    style: DashboardStyles.greetingTextStyle,
                  ),

                  Text(
                    "Lets take care of your health today",
                    style: DashboardStyles.cardSubtitleTextStyle.copyWith(
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // 🔔 RIGHT SIDE: Notification
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              );
            },
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: DashboardStyles.primaryPurple.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications,
                size: 24,
                color: DashboardStyles.primaryPurple,
              ),
            ),
          ),
        ],
      ),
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
          // Steps card (taller, on the left)
          Expanded(
            flex: 1,
            child: HealthCard(
              title: 'Steps',
              value: todaySteps.toString(), // ✅ LIVE
              unit: 'steps',
              icon: Icons.directions_walk,
              iconColor: DashboardStyles.primaryBlue,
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
              height: 226,
            ),
          ),
          const SizedBox(width: DashboardStyles.defaultPadding),
          // Water and Calories cards (stacked on the right with proper constraints)
          Expanded(
            flex: 1,
            child: Column(
              children: [
                HealthCard(
                  title: _healthData[2].title,
                  value: (waterMl / 1000).toStringAsFixed(1),
                  unit: 'liters',
                  icon: _healthData[2].icon,
                  iconColor: _healthData[2].iconColor,
                  onTap: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => HealthDetailScreen(
        healthData: HealthData(
          title: 'Water',
          value: (waterMl / 1000).toStringAsFixed(1),
          unit: 'liters',
          icon: Icons.water_drop,
          iconColor: DashboardStyles.primaryBlue,
          progress: (waterMl / dailyWaterGoal).clamp(0.0, 1.0),
        ),
        onAddWater: (ml) {
          setState(() {
            waterMl += ml;
          });
          _saveWater();
        },
      ),
    ),
  );
},

                ),

                const SizedBox(height: DashboardStyles.defaultPadding),
                HealthCard(
                  title: _healthData[1].title, // Calories
                  value: caloriesBurned.toStringAsFixed(0),
                  unit: _healthData[1].unit,
                  icon: _healthData[1].icon,
                  iconColor: _healthData[1].iconColor,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => HealthDetailScreen(
                          healthData: HealthData(
                            title: 'Calories',
                            value: caloriesBurned.toStringAsFixed(0),
                            unit: 'kcal',
                            icon: Icons.local_fire_department,
                            iconColor: DashboardStyles.primaryGreen,
                            progress: (caloriesBurned / 500).clamp(0.0, 1.0),
                          ),
                        ),
                      ),
                    );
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
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => HealthDetailScreen(
                          healthData: HealthData(
                            title: 'Distance',
                            value: distanceKm.toStringAsFixed(2),
                            unit: 'km',
                            icon: Icons.route,
                            iconColor: DashboardStyles.primaryPurple,
                            progress: (distanceKm / 4).clamp(0.0, 1.0),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedSliders() {
    return _buildSliderBanner(_healthBanners, 'Health Tips');
  }

  Widget _buildSliderBanner(List<String> items, String title) {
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
                      color: DashboardStyles.cardColor,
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
              title: _healthData[3].title,
              value: _healthData[3].value,
              unit: _healthData[3].unit,
              icon: _healthData[3].icon,
              iconColor: _healthData[3].iconColor,
              onTap: () {
                HapticFeedback.lightImpact();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        HealthDetailScreen(healthData: _healthData[3]),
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
                    builder: (context) => const MoodDetailScreen(),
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

              ProgressRing(
                title: _healthData[2].title,
                value: _healthData[2].value,
                unit: _healthData[2].unit,
                progress: _healthData[2].progress!,
                color: _healthData[2].iconColor,
                onTap: () {
                  HapticFeedback.lightImpact();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProgressDetailScreen(
                        title: _healthData[2].title,
                        value: _healthData[2].value,
                        unit: _healthData[2].unit,
                        progress: _healthData[2].progress!,
                        color: _healthData[2].iconColor,
                      ),
                    ),
                  );
                },
              ),
              ProgressRing(
                title: _healthData[3].title,
                value: _healthData[3].value,
                unit: _healthData[3].unit,
                progress: _healthData[3].progress!,
                color: _healthData[3].iconColor,
                onTap: () {
                  HapticFeedback.lightImpact();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProgressDetailScreen(
                        title: _healthData[3].title,
                        value: _healthData[3].value,
                        unit: _healthData[3].unit,
                        progress: _healthData[3].progress!,
                        color: _healthData[3].iconColor,
                      ),
                    ),
                  );
                },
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
        borderRadius: BorderRadius.circular(DashboardStyles.cardBorderRadius),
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
                      builder: (context) => const WeeklyAnalyticsScreen(),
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
          Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              color: DashboardStyles.backgroundColor,
              borderRadius: BorderRadius.circular(
                DashboardStyles.cardBorderRadius,
              ),
            ),
            child: const Center(
              child: Text(
                'Chart Placeholder',
                style: DashboardStyles.cardSubtitleTextStyle,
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
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      ActivityDetailScreen(activity: _activities[index]),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMoodSnapshot() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: DashboardStyles.defaultPadding,
      ),
      child: HealthCard(
        title: 'Mood Snapshot',
        value: 'Feeling Good',
        unit: '',
        icon: Icons.sentiment_very_satisfied,
        iconColor: Colors.amber,
        onTap: () {
          HapticFeedback.lightImpact();
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const MoodDetailScreen()),
          );
        },
      ),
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
          _buildNavItem(Icons.medication, 'Medications', 1),
          _buildNavItem(Icons.fitness_center, 'Activities', 2),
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
