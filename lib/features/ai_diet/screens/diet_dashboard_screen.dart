import 'package:flutter/material.dart';
import 'recipe_generator_screen.dart';
import 'weekly_planner_screen.dart';
import 'package:onboarding/features/ai_diet/models/user_model.dart';
import 'package:onboarding/features/ai_diet/services/image_service.dart';
import 'package:onboarding/features/ai_diet/services/storage_service.dart';

class DietDashboard extends StatefulWidget {
  final Map<String, dynamic> dietPlan;
  final UserModel user;

  const DietDashboard({super.key, required this.dietPlan, required this.user});

  @override
  State<DietDashboard> createState() => _DietDashboardState();
}

class _DietDashboardState extends State<DietDashboard> {
  int consumedKcal = 0; // Tracks real-time calorie additions

  void _addCalories(int kcal) {
    setState(() {
      consumedKcal += kcal;
    });
  }

  @override
  Widget build(BuildContext context) {
    final int targetKcal = int.tryParse(widget.dietPlan['calories']?.toString() ?? "2000") ?? 2000;
    final List meals = widget.dietPlan['meals'] ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context, consumedKcal, targetKcal),
          
          SliverToBoxAdapter(child: _buildAIRecipeBanner(context)),

          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              child: Text(
                "Today's Menu",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _buildMealCard(context, meals[index]),
              childCount: meals.length,
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 20)),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, int current, int target) {
    double progress = current / target;
    return SliverAppBar(
      expandedHeight: 220.0,
      floating: false,
      pinned: true,
      backgroundColor: Colors.teal,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.teal, Color(0xFF1B5E20)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Daily Progress", style: TextStyle(color: Colors.white70, fontSize: 16)),
              const SizedBox(height: 5),
              Text(
                "$current / $target kcal",
                style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    backgroundColor: Colors.white24,
                    color: progress > 1.0 ? Colors.redAccent : Colors.orangeAccent,
                    minHeight: 10,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                progress > 1.0 ? "Over Target!" : "${target - current} kcal remaining",
                style: const TextStyle(color: Colors.white60, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.calendar_month, color: Colors.white),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const WeeklyPlannerScreen()),
          ),
        ),
      ],
    );
  }

  Widget _buildMealCard(BuildContext context, Map<String, dynamic> meal) {
    return FutureBuilder<String>(
      future: ImageService.getFoodImage(meal['name'] ?? "Healthy Food"),
      builder: (context, snapshot) {
        final imageUrl = snapshot.data ?? "";
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(15),
            leading: _buildMealImage(imageUrl, snapshot.connectionState == ConnectionState.waiting),
            title: Text(meal['name'] ?? "Meal", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            subtitle: Text("${meal['type']} • ${meal['calories']} kcal"),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            onTap: () => _showMealDetails(context, meal, imageUrl),
          ),
        );
      },
    );
  }

  Widget _buildMealImage(String url, bool isLoading) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 60, height: 60, color: Colors.green[50],
        child: isLoading 
          ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
          : Image.network(url, fit: BoxFit.cover, errorBuilder: (c, e, s) => const Icon(Icons.restaurant, color: Colors.green)),
      ),
    );
  }

  void _showMealDetails(BuildContext context, Map<String, dynamic> meal, String imageUrl) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
        height: MediaQuery.of(context).size.height * 0.85,
        child: Column(
          children: [
            _buildDetailsHeader(context, imageUrl),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(meal['name'] ?? "Meal", style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                    Text("${meal['calories']} Calories per serving", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w600, fontSize: 16)),
                    const Divider(height: 30),
                    Expanded(child: _buildRecipeContent(meal)),
                    const SizedBox(height: 20),
                    _buildAddButton(context, meal),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecipeContent(Map<String, dynamic> meal) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Ingredients", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          // Clean list for ingredients
          ...(meal['ingredients'] as List? ?? ["Check recipe for ingredients"]).map((item) => 
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text("• $item", style: const TextStyle(fontSize: 16, color: Colors.black87)),
            )),
          const SizedBox(height: 25),
          const Text("Instructions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          // Numbered steps for instructions
          ...(meal['instructions'] as List? ?? [meal['recipe'] ?? "No instructions provided."]).asMap().entries.map((entry) => 
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text("${entry.key + 1}. ${entry.value}", style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87)),
            )),
        ],
      ),
    );
  }

  Widget _buildDetailsHeader(BuildContext context, String imageUrl) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
          child: Image.network(imageUrl, height: 220, width: double.infinity, fit: BoxFit.cover, 
            errorBuilder: (c, e, s) => Container(height: 220, color: Colors.green[100], child: const Icon(Icons.restaurant, size: 50, color: Colors.green))),
        ),
        Positioned(top: 15, right: 15, child: CircleAvatar(backgroundColor: Colors.black38, child: IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => Navigator.pop(context)))),
      ],
    );
  }

  Widget _buildAddButton(BuildContext context, Map<String, dynamic> meal) {
    return SizedBox(
      width: double.infinity, height: 55,
      child: ElevatedButton.icon(
        onPressed: () => _showDayPicker(context, meal),
        icon: const Icon(Icons.calendar_today),
        label: const Text("Add to Weekly Plan", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        style: ElevatedButton.styleFrom(backgroundColor: Colors.green[700], foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
      ),
    );
  }

  Widget _buildAIRecipeBanner(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(20), padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: const LinearGradient(colors: [Color(0xFFFF40AC), Color.fromARGB(255, 237, 85, 39)])),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Need Meal Ideas?", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text("Let our AI generate a personalized recipe just for you.", style: TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 15),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.deepOrange, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => RecipeGeneratorScreen(user: widget.user))),
            child: const Text("Generate with AI  ->", style: TextStyle(fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  void _showDayPicker(BuildContext context, Map<String, dynamic> meal) {
    final List<String> weekDays = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
    showModalBottomSheet(
      context: context, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Select a Day", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 25),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: weekDays.map((day) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: () async {
                          await StorageService.saveMealToDay(day, meal);
                          _addCalories(int.tryParse(meal['calories'].toString()) ?? 0);
                          Navigator.pop(context); // Close picker
                          Navigator.pop(context); // Close details
                          _showSuccessSnackBar(context, day, meal['name']);
                        },
                        child: CircleAvatar(radius: 30, backgroundColor: Colors.green.shade50, child: Text(day[0], style: TextStyle(color: Colors.green.shade700, fontWeight: FontWeight.bold))),
                      ),
                      const SizedBox(height: 8),
                      Text(day, style: const TextStyle(fontWeight: FontWeight.w500)),
                    ],
                  ),
                )).toList(),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showSuccessSnackBar(BuildContext context, String day, String mealName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Success! $mealName scheduled for $day"), backgroundColor: Colors.green.shade700, behavior: SnackBarBehavior.floating),
    );
  }
}