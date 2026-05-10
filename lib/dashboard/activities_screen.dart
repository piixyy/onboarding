import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:onboarding/features/symptom_checker/screens/symptom_checker_screen.dart';
import 'package:lottie/lottie.dart';
import 'package:onboarding/features/medicine_tracker/medicine_tracker_screen.dart';
import 'package:onboarding/features/lab_tests/screens/lab_tests_screen.dart';
import 'package:onboarding/features/doctors/presentation/screens/home_screen.dart';

class ActivitiesScreen extends StatefulWidget {
  const ActivitiesScreen({super.key});

  @override
  State<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends State<ActivitiesScreen> {
  final TextEditingController _searchController = TextEditingController();
  final List<Activity> _activities = [
    Activity(
      id: '1',
      name: 'Medication Reminder',
      description: 'Never miss a dose',
      lottiePath: 'assets/lottie/MedicineBox.json',
    ),
    Activity(
      id: '2',
      name: 'Symptom Checker',
      description: 'Identify health symptoms',
      lottiePath: 'assets/lottie/Symtomcheck.json',
    ),
    Activity(
      id: '3',
      name: 'Doctor Appointment',
      description: 'Schedule your visits',
      lottiePath: 'assets/lottie/Needdoctor.json',
    ),
    Activity(
      id: '4',
      name: 'Lab Tests',
      description: 'Book lab tests online',
      lottiePath: 'assets/lottie/ChemistryLab.json',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleFavorite(String activityId) {
    setState(() {
      _activities.indexWhere((activity) => activity.id == activityId);
    });
    HapticFeedback.lightImpact();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F5),
      appBar: AppBar(
        title: const Text(
          'Care',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Color(0xFF2D3436),
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.arrow_back,
              color: Color(0xFF2D3436),
              size: 20,
            ),
          ),
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.of(context).pop();
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            /// SEARCH BAR
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Search...',
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),

            /// FEATURED BANNER
            Container(
              height: 200,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      color: Colors.white,
                      child: Center(
                        child: Image.asset(
                          'assets/images/healthBanner.jpg',
                          height: 150,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            /// GRID
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _activities.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.75,
                ),
                itemBuilder: (context, index) {
                  final activity = _activities[index];
                  return ActivityCard(
                    activity: activity,
                    onFavoritePressed: () => _toggleFavorite(activity.id),
                    onTap: () {
                      if (activity.name == 'Symptom Checker') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SymptomCheckerPage(),
                          ),
                        );
                      } else if (activity.name == 'Medication Reminder') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MedicineTrackerScreen(),
                          ),
                        );
                      } else if (activity.name == 'Lab Tests') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LabTestsScreen(),
                          ),
                        );
                      } else if (activity.name == 'Doctor Appointment') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MainScreen(),
                          ),
                        );
                      }
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class ActivityCard extends StatelessWidget {
  final Activity activity;
  final VoidCallback onFavoritePressed;
  final VoidCallback onTap;

  const ActivityCard({
    super.key,
    required this.activity,
    required this.onFavoritePressed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              flex: 3,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                child: Lottie.asset(
                  activity.lottiePath,
                  height: 120,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      activity.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3436),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      activity.description,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF636E72),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Activity {
  final String id;
  final String name;
  final String description;
  final String lottiePath;

  Activity({
    required this.id,
    required this.name,
    required this.description,
    required this.lottiePath,
  });
}
