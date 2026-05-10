import 'package:flutter/material.dart';
import 'entry_screen.dart';
import 'history_screen.dart'; // Ensure you have this created from previous steps

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Controller to handle the swiping logic
  final PageController _pageController = PageController();
  
  // Track current index to change background color
  int _currentPage = 0;

  final List<Map<String, dynamic>> moods = const [
    {'emoji': '🤩', 'label': 'Awesome', 'color': Color(0xFFFFD180), 'sub': 'Feeling on top of the world!'},
    {'emoji': '🙂', 'label': 'Good', 'color': Color(0xFFA5D6A7), 'sub': 'Everything is going well.'},
    {'emoji': '😐', 'label': 'Meh', 'color': Color(0xFFFFF59D), 'sub': 'Just an average day.'},
    {'emoji': '😔', 'label': 'Bad', 'color': Color(0xFF90CAF9), 'sub': 'Feeling a bit down.'},
    {'emoji': '😫', 'label': 'Awful', 'color': Color(0xFFEF9A9A), 'sub': 'Today was really tough.'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // We extend the body behind the AppBar for a seamless look
      extendBodyBehindAppBar: true, 
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded, color: Colors.black87, size: 30),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HistoryScreen()),
              );
            },
          ),
          const SizedBox(width: 10),
        ],
      ),
      // AnimatedContainer makes the color change "slow" and smooth
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 600),
        color: moods[_currentPage]['color'],
        child: PageView.builder(
          controller: _pageController,
          itemCount: moods.length,
          onPageChanged: (index) {
            setState(() {
              _currentPage = index;
            });
          },
          itemBuilder: (context, index) {
            final mood = moods[index];
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "How are you feeling?",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w300, letterSpacing: 1.2),
                ),
                const SizedBox(height: 60),
                
                // Big Hero Emoji
                Text(
                  mood['emoji'],
                  style: const TextStyle(fontSize: 120),
                ),
                
                const SizedBox(height: 20),
                Text(
                  mood['label'],
                  style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  mood['sub'],
                  style: const TextStyle(fontSize: 18, color: Colors.black54),
                ),
                
                const SizedBox(height: 80),
                
                // The "Log" Button
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EntryScreen(selectedMood: mood['label']),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(40),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        )
                      ],
                    ),
                    child: Text(
                      "I am Feeling ${mood['label']}",
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}