import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/theme/dashboard_styles.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final user = FirebaseAuth.instance.currentUser;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  
   // --- HELPER METHODS ---

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 80,
      pinned: true,
      backgroundColor: const Color(0xFFF8F9FB),
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          'Profile',
          style: DashboardStyles.greetingStyle.copyWith(fontSize: 20),
        ),
        titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
      ),
    );
  }

  Widget _buildUserHeader(User? user) {
    return Column(
      children: [
        CircleAvatar(
          radius: 50,
          backgroundColor: const Color(0xFF4A90E2).withValues(alpha: 0.1),
          child: const Icon(Icons.person, size: 50, color: Color(0xFF4A90E2)),
        ),
        const SizedBox(height: 12),
        Text(
          user?.displayName ?? 'User Name',
          style: DashboardStyles.sectionTitleStyle,
        ),
        Text(
          user?.email ?? 'email@example.com',
          style: TextStyle(color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Widget _buildMetricCard(
    String title,
    String current,
    String goal,
    IconData icon,
    Color color,
  ) {
    // Calculate progress for the bar (0.0 to 1.0)
    double currentVal = double.tryParse(current) ?? 0;
    double goalVal = double.tryParse(goal) ?? 1;
    double progress = currentVal / goalVal;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ActivityDetailScreen(
              title: title,
              currentValue: current,
              goalValue: goal,
              icon: icon,
              color: color,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 10),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 24),
                Text(
                  "$current / $goal",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            const Spacer(),
            // Progress bar makes it look professional
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                backgroundColor: color.withValues(alpha: 0.1),
                valueColor: AlwaysStoppedAnimation<Color>(color),
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

 @override
Widget build(BuildContext context) {
  final User? user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    Future.microtask(() {
      Navigator.of(context).pushNamedAndRemoveUntil(
        '/login',
        (route) => false,
      );
    });

    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }

  final String todayId =
      DateTime.now().toIso8601String().split('T')[0];

  return Scaffold(
    backgroundColor: const Color(0xFFF8F9FB),
    body: StreamBuilder<DocumentSnapshot>(
      stream: _firestore
          .collection('users')
          .doc(user.uid)
          .collection('daily_stats')
          .doc(todayId)
          .snapshots(),
        builder: (context, activitySnapshot) {
          // We also need the user's base profile (height, weight, etc.)
          return StreamBuilder<DocumentSnapshot>(
            stream: _firestore.collection('users').doc(user.uid).snapshots(),
            builder: (context, userSnapshot) {
              if (userSnapshot.hasError || activitySnapshot.hasError) {
                return const Center(child: Text("Something went wrong"));
              }

              if (userSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              // Data from the main User document
              Map<String, dynamic> userData =
                  userSnapshot.data?.data() as Map<String, dynamic>? ?? {};

              // Data from the Daily Stats sub-collection
              Map<String, dynamic> dailyData =
                  activitySnapshot.data?.data() as Map<String, dynamic>? ?? {};

              // --- Dynamic Extraction ---
String height = userData['height']?.toString() ?? "0";
String weight = userData['weight']?.toString() ?? "0";
String age = userData['age']?.toString() ?? "0";
String gender = userData['gender']?.toString() ?? "Not Set";

// --- NEW: Extract the Goals you just saved ---
// We use fallback values (like "10000") so the app isn't empty on first run
String stepGoal = userData['step_goal']?.toString() ?? "10000";
String waterGoal = userData['water_goal']?.toString() ?? "3.0";
String calorieGoal = userData['calorie_goal']?.toString() ?? "2500";
String distanceGoal = userData['distance_goal']?.toString() ?? "5.0";

// Activity data (Progress)
String steps = dailyData['steps']?.toString() ?? "0";
String water = dailyData['water']?.toString() ?? "0";
String calories = dailyData['calories']?.toString() ?? "0";
String distance = dailyData['distance']?.toString() ?? "0";
              return CustomScrollView(
                slivers: [
                  _buildAppBar(),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          _buildUserHeader(user),
                          const SizedBox(height: 30),

                          _buildSectionHeader("Daily Activity"),
                          const SizedBox(height: 12),
                          GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 2,
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 16,
                            childAspectRatio: 1.4,
                            children: [
                              _buildMetricCard(
                                "Steps",
                                steps,
                                stepGoal,
                                Icons.directions_walk,
                                Colors.orange,
                              ),
                              _buildMetricCard(
                                "Water",
                                water,
                                waterGoal,
                                Icons.local_drink,
                                Colors.blue,
                              ),
                              _buildMetricCard(
                                "Calories",
                                calories,
                                calorieGoal,
                                Icons.local_fire_department,
                                Colors.redAccent,
                              ),
                              _buildMetricCard(
                                "Distance",
                                distance,
                                distanceGoal,
                                Icons.map,
                                Colors.green,
                              ),
                            ],
                          ),

                          const SizedBox(height: 30),

                          _buildSectionHeader("Personal Details"),
                          const SizedBox(height: 12),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.03),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                _buildInfoTile(
                                  "Gender",
                                  gender,
                                  Icons.person_outline,
                                  () => _showGenderPicker(gender),
                                ),
                                const Divider(height: 1, indent: 60),
                                _buildInfoTile(
                                  "Height",
                                  "$height cm",
                                  Icons.height,
                                  () => _showEditDialog(
                                    "height",
                                    "Height",
                                    height,
                                    TextInputType.number,
                                    isActivity: false,
                                  ),
                                ),
                                const Divider(height: 1, indent: 60),
                                _buildInfoTile(
                                  "Weight",
                                  "$weight kg",
                                  Icons.monitor_weight_outlined,
                                  () => _showEditDialog(
                                    "weight",
                                    "Weight",
                                    weight,
                                    TextInputType.number,
                                    isActivity: false,
                                  ),
                                ),
                                const Divider(height: 1, indent: 60),
                                _buildInfoTile(
                                  "Age",
                                  age,
                                  Icons.cake_outlined,
                                  () => _showEditDialog(
                                    "age",
                                    "Age",
                                    age,
                                    TextInputType.number,
                                    isActivity: false,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 30),

                          _buildProfileOption(
                            'Logout',
                            Icons.logout,
                            Colors.redAccent,
                            () => _logout(),
                          ),

                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

 

  Widget _buildInfoTile(
    String label,
    String value,
    IconData icon,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF4A90E2)),
      title: Text(
        label,
        style: const TextStyle(fontSize: 13, color: Colors.grey),
      ),
      subtitle: Text(
        value,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
      trailing: const Icon(Icons.edit_note, size: 22, color: Colors.grey),
      onTap: onTap,
    );
  }

  Widget _buildSectionHeader(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Color(0xFF2D3436),
        ),
      ),
    );
  }

  Widget _buildProfileOption(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return ListTile(
      onTap: onTap,
      tileColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      leading: CircleAvatar(
        backgroundColor: color.withOpacity(0.1),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 14),
    );
  }

  Future<void> _updateUserData(String field, dynamic newValue, {bool isActivity = false}) async {
    if (user == null) return;

    try {
      if (isActivity) {
        final String todayId = DateTime.now().toIso8601String().split('T')[0];
        await _firestore
            .collection('users')
            .doc(user!.uid)
            .collection('daily_stats')
            .doc(todayId)
            .set({
          field: newValue,
        }, SetOptions(merge: true));
      } else {
        await _firestore.collection('users').doc(user!.uid).set({
          field: newValue,
        }, SetOptions(merge: true));
      }
    } catch (e) {
      debugPrint("Error updating $field: $e");
      // Now 'mounted' and 'context' will work because we are inside the State class
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to update $field")),
        );
      }
    }
  }

  // --- DIALOGS ---

 void _showEditDialog(
  String field,
  String label,
  String currentValue,
  TextInputType keyboard, {
  bool isActivity = false, // Added this named parameter
}) {
  TextEditingController controller = TextEditingController(text: currentValue);
  
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text("Edit $label"),
      content: TextField(
        controller: controller,
        keyboardType: keyboard,
        autofocus: true,
        decoration: InputDecoration(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.grey[100],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: () {
            // Pass the isActivity flag here
            _updateUserData(field, controller.text, isActivity: isActivity);
            Navigator.pop(context);
          },
          child: const Text("Save"),
        ),
      ],
    ),
  );
}

void _showGenderPicker(String currentGender) {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
    ),
    builder: (context) => Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: ["Male", "Female", "Other"]
            .map(
              (g) => ListTile(
                title: Text(
                  g,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                onTap: () {
                  // Gender is NOT a daily activity, so isActivity remains false
                  _updateUserData("gender", g, isActivity: false);
                  Navigator.pop(context);
                },
              ),
            )
            .toList(),
      ),
    ),
  );
}


Future<void> _logout() async {
  try {
    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    Navigator.of(context).pushNamedAndRemoveUntil(
      '/login',
      (route) => false,
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Logout failed")),
    );
  }
}

}



class ActivityDetailScreen extends StatelessWidget {
  final String title;
  final String currentValue;
  final String goalValue;
  final IconData icon;
  final Color color;

  const ActivityDetailScreen({
    required this.title,
    required this.currentValue,
    required this.goalValue,
    required this.icon,
    required this.color,
    super.key,
  });

  // Helper to determine the Firestore field name based on title
  String _getGoalField() {
    switch (title.toLowerCase()) {
      case 'steps': return 'step_goal';
      case 'water': return 'water_goal';
      case 'calories': return 'calorie_goal';
      case 'distance': return 'distance_goal';
      default: return '${title.toLowerCase()}_goal';
    }
  }

  void _showGoalEditDialog(BuildContext context) {
    TextEditingController controller = TextEditingController(text: goalValue);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Set Daily $title Goal"),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          autofocus: true,
          decoration: InputDecoration(
            hintText: "Enter new goal",
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            suffixText: title == "Water" ? "L" : (title == "Distance" ? "km" : ""),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              final user = FirebaseAuth.instance.currentUser;
              if (user != null) {
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(user.uid)
                    .set({
                  _getGoalField(): controller.text,
                }, SetOptions(merge: true));
              }
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text("Update Goal"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: Text("$title Details"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          // Progress Header
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem("Current", currentValue),
                Container(width: 1, height: 50, color: Colors.white24),
                _buildStatItem("Goal", goalValue),
              ],
            ),
          ),

          // Edit Goal Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ListTile(
              onTap: () => _showGoalEditDialog(context),
              tileColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              leading: Icon(Icons.edit_calendar, color: color),
              title: Text("Adjust Daily $title Goal"),
              subtitle: const Text("Consistency is key to reaching your targets"),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
