import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import 'package:onboarding/features/sleep_tracker/screens/sleep_tracker_screen.dart';

class MedicationsScreen extends StatefulWidget {
  const MedicationsScreen({Key? key}) : super(key: key);

  @override
  State<MedicationsScreen> createState() => _MedicationsScreenState();
}

class _MedicationsScreenState extends State<MedicationsScreen> {
  final TextEditingController _searchController = TextEditingController();

  final List<MedicationActivity> _medicationActivities = [
    MedicationActivity(
      id: '1',
      name: 'Diet Planner',
      description: 'Eat healthy everyday',
      lottiePath: 'assets/lottie/foodcalories.json',
    ),
    MedicationActivity(
      id: '2',
      name: 'Workout planner',
      description: 'Set your fitness goals',
      lottiePath: 'assets/lottie/Burncalories.json',
    ),
    MedicationActivity(
      id: '3',
      name: 'Mood Tracker',
      description: 'Track your daily mood',
      lottiePath: 'assets/lottie/Happyme.json',
    ),
    MedicationActivity(
      id: '4',
      name: 'Sleep Tracker',
      description: 'Monitor your sleep patterns',
      lottiePath: 'assets/lottie/alarmclock.json',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F5),
      appBar: AppBar(
        title: const Text(
          'Fitness',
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
                  color: Colors.black.withOpacity(0.05),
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
            Navigator.pop(context);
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
                    hintText: 'Search medicine...',
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),

            /// FEATURED MEDICATION BANNER
            Container(
              height: 200,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  color: Colors.white,
                  child: Center(
                    child: Image.asset(
                      'assets/images/healthBanner.jpg',
                      height: 140,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            /// GRID
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _medicationActivities.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.75,
                ),
                itemBuilder: (context, index) {
                  final activity = _medicationActivities[index];
                  return MedicationCard(
                    activity: activity,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      // TODO: Navigate to respective medication screens

                      if (activity.id == '4') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SleepTrackerScreen(),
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

class MedicationCard extends StatelessWidget {
  final MedicationActivity activity;
  final VoidCallback onTap;

  const MedicationCard({Key? key, required this.activity, required this.onTap})
    : super(key: key);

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
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: Lottie.asset(activity.lottiePath, fit: BoxFit.contain),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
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

class MedicationActivity {
  final String id;
  final String name;
  final String description;
  final String lottiePath;

  MedicationActivity({
    required this.id,
    required this.name,
    required this.description,
    required this.lottiePath,
  });
}
