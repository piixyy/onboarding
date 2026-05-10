import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'workout_detail_screen.dart';
import '/services/workout_ai_service.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:onboarding/features/workout/services/pixabay_service.dart';

// 1. Changed to StatefulWidget
class WorkoutLibraryScreen extends StatefulWidget {
  const WorkoutLibraryScreen({
    super.key,
  }); // Removed 'const' if needed, but 'super.key' is fine here

  @override
  State<WorkoutLibraryScreen> createState() => _WorkoutLibraryScreenState();
}

class _WorkoutLibraryScreenState extends State<WorkoutLibraryScreen> {
  final WorkoutAIService _aiService = WorkoutAIService();

  Map<String, dynamic> mainData = {};
  Map<String, dynamic> preferences = {};
  // Add this at the top of your _WorkoutLibraryScreenState

  final currentUser = FirebaseAuth.instance.currentUser!;

  // 3. Define the Workout Plan holders (these hold the JSON from the AI)
  Map<String, dynamic>? _homeWorkout;
  Map<String, dynamic>? _gymWorkout;
  Map<String, dynamic>? _yogaWorkout;
  Map<String, dynamic>? _wakeupWorkout;

 final Map<String, List<Map<String, String>>> _categoryExercises = {
  "Abs": [
    {"name": "Standard Crunches", "reps": "3 sets of 20", "img": "assets/images/crunches.jpg"},
    {"name": "Plank Hold", "reps": "3 sets of 1 min", "img": "assets/images/plank.jpg"},
    {"name": "Leg Raises", "reps": "3 sets of 15", "img": "assets/images/leg_raises.jpg"},
    {"name": "Russian Twists", "reps": "3 sets of 30", "img": "assets/images/twists.jpg"},
    {"name": "Bicycle Crunches", "reps": "3 sets of 20", "img": "assets/images/bicycle.jpg"},
    {"name": "Mountain Climbers", "reps": "3 sets of 45 sec", "img": "assets/images/climbers.jpg"},
    {"name": "V-Sits", "reps": "3 sets of 12", "img": "assets/images/vsits.jpg"},
    {"name": "Reverse Crunches", "reps": "3 sets of 15", "img": "assets/images/rev_crunches.jpg"},
    {"name": "Flutter Kicks", "reps": "3 sets of 30 sec", "img": "assets/images/flutter.jpg"},
    {"name": "Heel Touches", "reps": "3 sets of 20", "img": "assets/images/heels.jpg"},
  ],
  "Arms": [
    {"name": "Bicep Curls", "reps": "3 sets of 12", "img": "assets/images/curls.jpg"},
    {"name": "Tricep Dips", "reps": "3 sets of 10", "img": "assets/images/dips.jpg"},
    {"name": "Push-ups (Close Grip)", "reps": "3 sets of 12", "img": "assets/images/pushups_close.jpg"},
    {"name": "Hammer Curls", "reps": "3 sets of 12", "img": "assets/images/hammer.jpg"},
    {"name": "Overhead Extension", "reps": "3 sets of 12", "img": "assets/images/overhead.jpg"},
    {"name": "Plank Taps", "reps": "3 sets of 20", "img": "assets/images/plank_taps.jpg"},
    {"name": "Diamond Pushups", "reps": "3 sets of 8", "img": "assets/images/diamond.jpg"},
    {"name": "Chin-ups", "reps": "3 sets of 5", "img": "assets/images/chinups.jpg"},
    {"name": "Shadow Boxing", "reps": "3 sets of 1 min", "img": "assets/images/boxing.jpg"},
    {"name": "Wall Pushups", "reps": "3 sets of 15", "img": "assets/images/wall_push.jpg"},
  ],
  "Legs": [
    {"name": "Air Squats", "reps": "3 sets of 20", "img": "assets/images/squats.jpg"},
    {"name": "Walking Lunges", "reps": "3 sets of 12 per leg", "img": "assets/images/lunges.jpg"},
    {"name": "Glute Bridges", "reps": "3 sets of 15", "img": "assets/images/bridges.jpg"},
    {"name": "Calf Raises", "reps": "3 sets of 20", "img": "assets/images/calves.jpg"},
    {"name": "Wall Sit", "reps": "3 sets of 45 sec", "img": "assets/images/wallsit.jpg"},
    {"name": "Sumo Squats", "reps": "3 sets of 15", "img": "assets/images/sumo.jpg"},
    {"name": "Jump Squats", "reps": "3 sets of 12", "img": "assets/images/jumpsquat.jpg"},
    {"name": "Side Lunges", "reps": "3 sets of 10 per side", "img": "assets/images/side_lunge.jpg"},
    {"name": "Bulgarian Split Squats", "reps": "3 sets of 8 per leg", "img": "assets/images/split_squat.jpg"},
    {"name": "Step Ups", "reps": "3 sets of 12 per leg", "img": "assets/images/stepups.jpg"},
  ],
  "Chest": [
    {"name": "Standard Pushups", "reps": "3 sets of 15", "img": "assets/images/pushups.jpg"},
    {"name": "Incline Pushups", "reps": "3 sets of 12", "img": "assets/images/incline.jpg"},
    {"name": "Decline Pushups", "reps": "3 sets of 10", "img": "assets/images/decline.jpg"},
    {"name": "Wide Pushups", "reps": "3 sets of 12", "img": "assets/images/wide_push.jpg"},
    {"name": "Burpees", "reps": "3 sets of 10", "img": "assets/images/burpees.jpg"},
    {"name": "Chest Dips", "reps": "3 sets of 8", "img": "assets/images/chestdips.jpg"},
    {"name": "Plank to Pushup", "reps": "3 sets of 10", "img": "assets/images/plank_push.jpg"},
    {"name": "Cobra Stretch", "reps": "3 sets of 30 sec", "img": "assets/images/cobra.jpg"},
    {"name": "Chest Squeeze", "reps": "3 sets of 15", "img": "assets/images/squeeze.jpg"},
    {"name": "Plyometric Pushups", "reps": "3 sets of 8", "img": "assets/images/plyo.jpg"},
  ],
};

  String getLocalImagePath(String category) {
    // Converts "Fat Burn" -> "fat_burn"
    String fileName = category.toLowerCase().replaceAll(' ', '_');
    return 'assets/images/$fileName.jpg';
  }

  @override
  void initState() {
    super.initState();

    // Wrap in a function to use 'await'
    initSequence();
  }

  Future<void> initSequence() async {
    // FIRST: Wait for user data (Age, Weight, etc.)
    await _loadUserData();

    // SECOND: Now that mainData is full, call the AI
    if (mounted) {
      // Fetch all three so every tab is ready
      await Future.wait([
        fetchPlan("Home"),
        fetchPlan("Gym"),
        fetchPlan("Yoga"),
        fetchPlan("Wakeup"), // Added the new category!
      ]);
    }
  }

  // Helper to organize the calls
  Future<void> _fetchAllPlans() async {
    // We can fetch them in order or use Future.wait
    await fetchPlan("Home");
    await fetchPlan("Gym");
    await fetchPlan("Yoga");
  }

  Future<void> _ensureWorkoutHasImage(String workoutId, String imageUrl) async {
    try {
      await FirebaseFirestore.instance
          .collection('workouts')
          .doc(workoutId)
          .set({
            'imageUrl': imageUrl,
          }, SetOptions(merge: true)); // Use set + merge instead of update
    } catch (e) {
      debugPrint("Firestore Error: $e");
      // This prevents the "Unhandled Exception" crash
    }
  }

  @override
  Widget build(BuildContext context) {
    // If data isn't ready, show loading
    if (mainData.isEmpty) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Colors.blueAccent),
        ),
      );
    }

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              _buildSliverAppBar(mainData, preferences),
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    _buildTopHeroBanner(),
                    // Fixed: Ensure this calls _buildFlexibleStat inside!
                    _buildUserStatsBar(mainData),
                    _buildSectionHeader(
                      "AI Plan: ${preferences['goal'] ?? 'Fitness'}",
                    ),
                    _buildLargeAIPlanCard(),
                  ],
                ),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _SliverAppBarDelegate(
                  TabBar(
                    labelColor: Colors.blueAccent,
                    unselectedLabelColor: Colors.grey[600],
                    indicatorColor: Colors.blueAccent,
                    indicatorWeight: 3,
                    tabs: const [
                      Tab(text: "Home"),
                      Tab(text: "Gym"),
                      Tab(text: "Yoga"),
                    ],
                  ),
                ),
              ),
            ];
          },
          // Using a Key here helps the TabBarView stay synced
          body: TabBarView(
            key: const PageStorageKey<String>('workoutTabs'),
            children: [
              _buildWorkoutTabContent("Home", preferences),
              _buildWorkoutTabContent("Gym", preferences),
              _buildWorkoutTabContent("Yoga", preferences),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _loadUserData() async {
    try {
      // 1. Try to get real data
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get();

      if (doc.exists) {
        setState(() {
          mainData = doc.data() as Map<String, dynamic>;
        });
      } else {
        // 2. FALLBACK: If Firestore is empty, set default values
        // This prevents the "Infinite Spinner"
        setState(() {
          mainData = {"age": "25", "goal": "Fitness", "level": "Beginner"};
        });
      }
    } catch (e) {
      debugPrint("Firestore Error: $e");
      // Even on error, set dummy data so the AI can still try to work
      setState(() {
        mainData = {"goal": "General Health"};
      });
    }
  }

 Future<void> fetchPlan(String category) async {
  try {
    // Define it here FIRST
    final Map<String, dynamic> testPlan = {
      "id": "test_123",
      "title": "Test $category Workout",
      "duration": "15",
      "difficulty": "Easy",
      "imageUrl": "https://images.pexels.com/photos/1552242/pexels-photo-1552242.jpeg",
    };

    if (mounted) {
      setState(() {
        // Now 'testPlan' is defined and can be used here
        if (category == "Home") _homeWorkout = testPlan;
        if (category == "Gym") _gymWorkout = testPlan;
        if (category == "Yoga") _yogaWorkout = testPlan;
        if (category == "Wakeup") _wakeupWorkout = testPlan;
      });
    }
  } catch (e) {
    debugPrint("Error: $e");
  }
}

  // 3. Now your staggered caller will work!
  Future<void> fetchAllPlans() async {
    await fetchPlan("Home");
    await Future.delayed(const Duration(milliseconds: 500));
    await fetchPlan("Gym");
    await Future.delayed(const Duration(milliseconds: 500));
    await fetchPlan("Yoga");
  }


  Widget _buildUserStatsBar(Map<String, dynamic> data) {
    // BMI Calculation
    double weight = double.tryParse(data['weight']?.toString() ?? '0') ?? 0;
    double height = double.tryParse(data['height']?.toString() ?? '0') ?? 0;
    String bmiResult = "--";
    if (height > 0 && weight > 0) {
      bmiResult = (weight / ((height / 100) * (height / 100))).toStringAsFixed(
        1,
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      padding: const EdgeInsets.symmetric(
        vertical: 12,
        horizontal: 4,
      ), // Reduced horizontal padding
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      // Change this section inside _buildUserStatsBar
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildFlexibleStat(
            Icons.cake_outlined,
            "${data['age'] ?? '--'}",
            "Age",
          ),
          _buildVerticalDivider(),
          _buildFlexibleStat(
            Icons.monitor_weight_outlined,
            "${weight.toInt()}kg",
            "Weight",
          ),
          _buildVerticalDivider(),
          _buildFlexibleStat(Icons.speed_rounded, bmiResult, "BMI"),
          _buildVerticalDivider(),
          _buildFlexibleStat(
            Icons.height_outlined,
            "${height.toInt()}cm",
            "Height",
          ),
          _buildVerticalDivider(),
          _buildFlexibleStat(
            Icons.fitness_center_rounded,
            data['preferences']?['fitnessLevel'] ?? 'Level',
            "Level",
          ),
        ],
      ),
    );
  }

  Widget _buildFlexibleStat(IconData icon, String value, String label) {
    return Flexible(
      child: Column(
        mainAxisSize:
            MainAxisSize.min, // Vital: takes up minimum vertical space
        children: [
          Icon(icon, size: 16, color: const Color(0xFF6366F1)), // Smaller icon
          const SizedBox(height: 4),
          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12, // Reduced to 12 for 5-item layout
              color: Color(0xFF1F2937),
            ),
            maxLines: 1,
            overflow:
                TextOverflow.ellipsis, // Clips text with '...' if too long
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 9, // Smaller label
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerticalDivider() {
    return Container(
      height: 30,
      width: 1,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(1),
      ),
    );
  }

  // --- NEW: TAB CONTENT BUILDER ---
  Widget _buildWorkoutTabContent(
    String category,
    Map<String, dynamic> userData,
  ) {
    return ListView(
      // CRITICAL: This allows the content to actually appear inside the NestedScrollView
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      padding: const EdgeInsets.only(top: 10, bottom: 30),
      children: [
        _buildSectionHeader("Target Specific Areas"),
        _buildHorizontalExerciseShelf(["Abs", "Arms", "Chest", "Legs"]),

        _buildSectionHeader("Quick Hits"),
        _buildHorizontalExerciseShelf(["Fat Burn", "Stretch", "Wakeup"]),

        _buildSectionHeader("Your AI $category Routine"),

        // This is where your AI card lives
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 0),
          child: _buildWorkoutList(category, userData),
        ),

        const SizedBox(height: 100), // Extra space so the bottom isn't cut off
      ],
    );
  }

  // --- UI HELPER METHODS (The ones that were missing) ---

  Widget _buildSliverAppBar(
    Map<String, dynamic> mainData,
    Map<String, dynamic> prefs,
  ) {
    return SliverAppBar(
      expandedHeight: 150.0, // Increased slightly more for comfortable spacing
      pinned: true,
      backgroundColor: Colors.white,
      elevation: 0,
      // Add an icon color so the back button is visible on white background
      iconTheme: const IconThemeData(color: Colors.black),
      flexibleSpace: FlexibleSpaceBar(
        expandedTitleScale:
            1.0, // Prevents the text from growing/shrinking weirdly
        centerTitle: false,
        titlePadding: const EdgeInsets.only(left: 20, bottom: 10, right: 20),
        title: Column(
          mainAxisSize: MainAxisSize
              .min, // Vital: prevents column from taking full height
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "SmartLife Library",
              style: TextStyle(
                color: Colors.black,
                fontSize: 18, // Reduced slightly to save vertical space
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            // USE WRAP INSTEAD OF ROW TO PREVENT OVERFLOW
            Wrap(
              spacing: 4.0, // Space between chips
              runSpacing: 2.0, // Space if they wrap to a second line
              children: [
                _buildBioChip("${mainData['age'] ?? '--'} yrs"),
                _buildBioChip("${mainData['bmi'] ?? '--'} BMI"),
                _buildBioChip(prefs['fitnessLevel'] ?? "Level"),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildLargeAIPlanCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2196F3), Color(0xFF00BCD4)],
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Personalized Daily Plan",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  "Based on your goals",
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.8)),
                ),
              ],
            ),
          ),
          const Icon(Icons.auto_awesome, color: Colors.white, size: 40),
        ],
      ),
    );
  }

  Widget _buildHorizontalExerciseShelf(List<String> categories) {
    return SizedBox(
      height: 180,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          // CALL THE METHOD HERE
          return _buildShelfItem(categories[index]);
        },
      ),
    );
  }

  Widget _buildBioChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.blueAccent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 10, color: Colors.blueAccent),
      ),
    );
  }

  Widget _buildTopHeroBanner() {
    // These could eventually come from your AI/Firebase
    final List<Map<String, dynamic>> bannerData = [
      {
        "title": "Daily Tip for Anya",
        "subtitle": "Drinking water increases muscle recovery by 15%!",
        "color": Colors.orangeAccent,
        "icon": Icons.lightbulb_outline,
      },
      {
        "title": "Morning Yoga Flow",
        "subtitle": "Perfect for your flexibility goal.",
        "color": Colors.purpleAccent,
        "icon": Icons.self_improvement,
      },
      {
        "title": "New HIIT Challenge",
        "subtitle": "Burn 300 calories in 20 minutes.",
        "color": Colors.redAccent,
        "icon": Icons.bolt,
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: CarouselSlider(
        options: CarouselOptions(
          height: 180.0,
          autoPlay: true,
          enlargeCenterPage: true,
          viewportFraction: 0.9,
          aspectRatio: 2.0,
          autoPlayInterval: const Duration(seconds: 5),
        ),
        items: bannerData.map((data) {
          return Builder(
            builder: (BuildContext context) {
              return Container(
                width: MediaQuery.of(context).size.width,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [data['color'], data['color'].withOpacity(0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -20,
                      bottom: -20,
                      child: Icon(
                        data['icon'],
                        size: 120,
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            data['title'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: 200,
                            child: Text(
                              data['subtitle'],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        }).toList(),
      ),
    );
  }

  Widget _buildWorkoutList(String category, Map<String, dynamic> userData) {
    // 1. Pick the correct saved variable
    Map<String, dynamic>? currentWorkout;
    if (category == "Home") currentWorkout = _homeWorkout;
    if (category == "Gym") currentWorkout = _gymWorkout;
    if (category == "Yoga") currentWorkout = _yogaWorkout;
    if (category == "Wakeup") currentWorkout = _wakeupWorkout;

    // 2. Loading state (matches your existing initState logic)
    if (currentWorkout == null) {
      return _buildLoadingState(category);
    }

    // 3. Error state
    if (currentWorkout.isEmpty) {
      return _buildEmptyState(category);
    }

    // 4. The UI Layout
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 20,
      ), // Adds breathing room at the bottom
      child: Column(
        mainAxisSize:
            MainAxisSize.min, // Prevents the column from taking infinite height
        children: [
          // Use '!' because we verified it's not null in step 2
          _buildAIWorkoutCard(currentWorkout, context),

          const SizedBox(height: 12),

          Center(
            child: TextButton.icon(
              onPressed: () => fetchPlan(category),
              icon: const Icon(
                Icons.auto_awesome,
                size: 18,
                color: Colors.blueAccent,
              ),
              label: Text(
                "Not feeling this? Try another",
                style: TextStyle(
                  color: Colors.blueAccent.withValues(alpha: 0.8),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState(String category) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: Colors.blueAccent),
          const SizedBox(height: 20),
          Text(
            "Crafting your $category session...",
            style: const TextStyle(
              fontStyle: FontStyle.italic,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShelfItem(String cat) {
    return InkWell(
    onTap: () {
      // Get the list of exercises for this specific category
      List<Map<String, String>> exercises = _categoryExercises[cat] ?? [];
      
      // Navigate to a Detail Screen (You'll need to create this)
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CategoryDetailScreen(
            categoryName: cat,
            exercises: exercises,
          ),
        ),
      );
    },
    child: Container(
      width: 150,
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand, // Makes the image fill the whole box
          children: [
            // 1. THE IMAGE
            Image.asset(getLocalImagePath(cat), fit: BoxFit.cover),
            // 2. THE GRADIENT (So you can actually see the white text)
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
                ),
              ),
            ),
            // 3. THE NAME
            Positioned(
              bottom: 15,
              left: 15,
              child: Text(
                cat, // "Abs", "Arms", etc.
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }

  Widget _buildAIWorkoutCard(
    Map<String, dynamic> workout,
    BuildContext context,
  ) {
    // 1. Corrected the call to match the 2-string signature
    final String workoutId = workout['id'] ?? '';
    final String currentImg = workout['imageUrl'] ?? '';

    // Only update Firestore if the image is missing
    if (workoutId.isNotEmpty && currentImg.isEmpty) {
      _ensureWorkoutHasImage(workoutId, "https://default-image-url.com");
    }

    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => WorkoutDetailScreen(workout: workout),
        ),
      ),
      child: Container(
        // ... rest of your UI code stays the same
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        height: 110,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
            ),
          ],
        ),
        child: Row(
          children: [
            // IMAGE SECTION
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                bottomLeft: Radius.circular(20),
              ),
              child: SizedBox(
                width: 110,
                height: 110,
                child: CachedNetworkImage(
                  imageUrl: workout['imageUrl'] ?? "",
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: Colors.grey[200],
                    child: const Icon(Icons.image),
                  ),
                  errorWidget: (context, url, error) => const Icon(
                    Icons.fitness_center,
                    color: Colors.blueAccent,
                  ),
                ),
              ),
            ),
            // TEXT SECTION
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      workout['title'] ?? "AI Workout",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      // --- ADD THESE TWO LINES ---
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      "${workout['duration']} mins • ${workout['difficulty']}",
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                      // --- ADD THESE TWO LINES ---
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 15),
              child: Icon(
                Icons.arrow_forward_ios,
                size: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String category) {
    return Center(
      child: Column(
        children: [
          const Icon(Icons.cloud_off, size: 40, color: Colors.grey),
          const Text("No plan found for this category."),
          TextButton(
            onPressed: () => fetchPlan(category),
            child: const Text("Generate Plan Now"),
          ),
        ],
      ),
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar);
  final TabBar _tabBar;

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Material(
      elevation: overlapsContent ? 4.0 : 0.0, // Adds shadow only when scrolling
      color: Colors.white,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) => false;

}

class CategoryDetailScreen extends StatelessWidget {
  final String categoryName; // e.g., "Abs"
  final List<Map<String, String>> exercises;

  const CategoryDetailScreen({
    super.key, 
    required this.categoryName, 
    required this.exercises
  });

  @override
  Widget build(BuildContext context) {
    // 1. Determine the placeholder based on the category
    String placeholderPath = 'assets/images/${categoryName.toLowerCase()}_default.jpg';

    return Scaffold(
      appBar: AppBar(
        title: Text("$categoryName Routine"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: exercises.length,
        itemBuilder: (context, index) {
          final ex = exercises[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)],
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(10),
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  placeholderPath, // <--- Uses the category placeholder
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  // Fallback if you haven't added the default image yet
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 60, height: 60, color: Colors.blueGrey[50],
                    child: const Icon(Icons.fitness_center),
                  ),
                ),
              ),
              title: Text(
                ex['name']!,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              subtitle: Text(
                ex['reps']!,
                style: TextStyle(color: Colors.grey[600]),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14),
            ),
          );
        },
      ),
    );
  }
}
