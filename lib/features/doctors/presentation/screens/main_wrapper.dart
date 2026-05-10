import 'package:flutter/material.dart';
import 'home_screen.dart'; // Your Practo-style Home
import 'my_appointments_screen.dart'; // The screen you just sent me

class MainWrapper extends StatefulWidget {
  const MainWrapper({super.key});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const MainScreen(),
    const MyAppointmentsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: const Color(0xFF283593), // Practo Dark Blue
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.search), label: "Find Doctors"),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: "Appointments"),
        ],
      ),
    );
  }
}