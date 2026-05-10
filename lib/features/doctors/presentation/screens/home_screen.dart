import 'package:flutter/material.dart';
import 'package:onboarding/features/doctors/presentation/screens/doctor_list_screen.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'my_appointments_screen.dart'; // Ensure this path is correct

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  // The list of screens for each tab
  final List<Widget> _screens = [
    const HomeContent(),           // Tab 0
    const MyAppointmentsScreen(),  // Tab 1
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F5),
      // IndexedStack keeps the state of your tabs alive
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
            )
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          selectedItemColor: const Color(0xFF283593),
          unselectedItemColor: Colors.grey,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: "Home",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_month_outlined),
              activeIcon: Icon(Icons.calendar_month),
              label: "Bookings",
            ),
          ],
        ),
      ),
    );
  }
}

// --- THIS IS YOUR ORIGINAL UI MOVED INTO A SEPARATE WIDGET ---

class HomeContent extends StatelessWidget {
  const HomeContent({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // 1. Blue Header with Search
        SliverAppBar(
          expandedHeight: 150,
          floating: false,
          pinned: true,
          backgroundColor: const Color(0xFF283593),
          flexibleSpace: FlexibleSpaceBar(
            background: Padding(
              padding: const EdgeInsets.fromLTRB(16, 60, 16, 0),
              child: Column(
                children: [
                  const Row(
                    children: [
                      Icon(Icons.location_on, color: Colors.white, size: 20),
                      SizedBox(width: 8),
                      Text(
                        "Mumbai",
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                      Icon(Icons.keyboard_arrow_down, color: Colors.white),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const TextField(
                      decoration: InputDecoration(
                        hintText: "Search for medicines, doctors...",
                        border: InputBorder.none,
                        icon: Icon(Icons.search, color: Colors.grey),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // 2. Main Service Cards
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                _buildMainCard("Physical\nAppointment", "At Hospital", Colors.white),
                const SizedBox(width: 12),
                _buildMainCard("Instant Video\nConsult", "Connect in 5 sec", Colors.white),
              ],
            ),
          ),
        ),

        // 3. Find a Doctor Section
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Find a Doctor",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) =>  DoctorListScreen(category: null)),
                    );
                  },
                  child: const Text("View All", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),

        // 4. Category Grid
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 20,
              crossAxisSpacing: 10,
              childAspectRatio: 0.8,
            ),
            delegate: SliverChildListDelegate([
              _buildCategoryItem(context, Icons.medical_services_outlined, "General\nPhysician", Colors.blue[50]!, "General Physician"),
              _buildCategoryItem(context, Icons.face, "Skin &\nHair", Colors.purple[50]!, "Dermatologist"),
              _buildCategoryItem(context, Icons.pregnant_woman, "Women's\nHealth", Colors.pink[50]!, "Gynecologist"),
              _buildCategoryItem(context, Icons.details, "Dental\nCare", Colors.orange[50]!, "Dentist"),
            ]),
          ),
        ),

        // 5. Offers Section
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text("Best Offers", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              CarouselSlider(
                options: CarouselOptions(
                  height: 180.0,
                  enlargeCenterPage: true,
                  autoPlay: true,
                  aspectRatio: 16 / 9,
                  viewportFraction: 0.85,
                ),
                items: [
                  _buildOfferCard("Book your surgery with an expert surgeon", "Advanced facilities", Colors.white),
                  _buildOfferCard("Free Consultation", "On your first visit", Colors.blue.shade50),
                ],
              ),
            ],
          ),
        ),

        // 6. Safe Surgeries Section
        SliverToBoxAdapter(
          child: Container(
            margin: const EdgeInsets.only(top: 24, bottom: 20),
            padding: const EdgeInsets.symmetric(vertical: 16),
            color: const Color(0xFF1A237E),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    "Safe and Secure surgeries",
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 160,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: [
                      _buildSurgeryCard("Total Knee Replacement", "Minimally Invasive"),
                      _buildSurgeryCard("Hair Transplant", "Advanced FUE Technique"),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // --- Helper Widgets moved here ---

  Widget _buildMainCard(String title, String sub, Color color) {
    return Expanded(
      child: Container(
        height: 150,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 4),
            Text(sub, style: const TextStyle(color: Colors.grey, fontSize: 10)),
            const Spacer(),
            const Align(alignment: Alignment.bottomRight, child: Icon(Icons.arrow_forward, color: Colors.blue)),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryItem(BuildContext context, IconData icon, String label, Color color, String specialty) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => DoctorListScreen(category: specialty)));
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(15)),
            child: Icon(icon, color: Colors.blue[800]),
          ),
          const SizedBox(height: 8),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildOfferCard(String title, String subtitle, Color bgColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(15)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text("SmartLife • care", style: TextStyle(color: Colors.cyan, fontWeight: FontWeight.bold, fontSize: 10)),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1A237E))),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildSurgeryCard(String title, String feature) {
    return Container(
      width: 250,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.blue.shade800, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(feature, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const Spacer(),
          const Text("View Details", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}