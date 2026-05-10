import 'package:flutter/material.dart';
import 'package:onboarding/features/lab_tests/models/lab_test_model.dart';
import 'package:onboarding/features/lab_tests/screens/test_details_screen.dart';
import 'booked_appointments.dart';

class LabTestsScreen extends StatelessWidget {
  const LabTestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffEEF5FF),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔹 Top Search Bar
              Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xff1E88E5), Color(0xff42A5F5)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Text(
                      "Test",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    // Inside the Row in your Search Bar Container
                    const Spacer(),
                    const Icon(Icons.search, color: Colors.white),
                    const SizedBox(width: 12),
                    IconButton(
                      icon: const Icon(
                        Icons.calendar_today,
                        color: Colors.white,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const BookedAppointmentsScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                "All Tests",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              // 🔹 Test Cards
              Expanded(
                child: ListView(
                  children: [
                    _LabTestCard(
                      test: LabTest(
                        id: "1",
                        title: "Blood Test",
                        imagePath: "assets/images/bloodtest.jpg",
                        price: "Free",
                        fastingRequired: true,
                        time: "24 Hours",
                      ),
                    ),
                    const SizedBox(height: 16),
                    _LabTestCard(
                      test: LabTest(
                        id: "2",
                        title: "Diabetes Test",
                        imagePath: "assets/images/diebites.jpg",
                        price: "Free",
                        fastingRequired: true,
                        time: "12 Hours",
                      ),
                    ),
                    SizedBox(height: 16),
                    _LabTestCard(
                      test: LabTest(
                        id: "3",
                        title: "Thyroid Test",
                        imagePath: "assets/images/thyroid.jpg",
                        price: "Free",
                        fastingRequired: true,
                        time: "12 Hours",
                      ),
                    ),
                    SizedBox(height: 16),
                    _LabTestCard(
                      test: LabTest(
                        id: "4",
                        title: "Liver Test",
                        imagePath: "assets/images/liverfunction.jpg",
                        price: "Free",
                        fastingRequired: true,
                        time: "12 Hours",
                      ),
                    ),
                    SizedBox(height: 16),
                    _LabTestCard(
                      test: LabTest(
                        id: "5",
                        title: "Kidney Test",
                        imagePath: "assets/images/kidney.jpg",
                        price: "Free",
                        fastingRequired: true,
                        time: "12 Hours",
                      ),
                    ),
                    SizedBox(height: 16),
                    _LabTestCard(
                      test: LabTest(
                        id: "6",
                        title: "Pregnancy Test",
                        imagePath: "assets/images/pregnancy.jpg",
                        price: "Free",
                        fastingRequired: true,
                        time: "12 Hours",
                      ),
                    ),
                    SizedBox(height: 16),
                    _LabTestCard(
                      test: LabTest(
                        id: "7",
                        title: "Full body Test",
                        imagePath: "assets/images/fullbody.jpg",
                        price: "Free",
                        fastingRequired: true,
                        time: "12 Hours",
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LabTestCard extends StatelessWidget {
  final LabTest test; // Pass the whole model

  const _LabTestCard({super.key, required this.test});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      // 🔹 Use Material and InkWell for the ripple effect
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () {
            // 🔹 Navigation happens here
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => TestDetailsScreen(test: test),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.asset(test.imagePath, fit: BoxFit.contain),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      test.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      test.price,
                      style: const TextStyle(
                        color: Color(0xff1E88E5),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // The rest of your InfoItems remain the same...
                Row(
                  children: const [
                    _InfoItem(
                      icon: Icons.calendar_today,
                      text: "21 Oct, 1:00 pm",
                    ),
                    SizedBox(width: 18),
                    _InfoItem(icon: Icons.timer, text: "3 min"),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey),
        const SizedBox(width: 5),
        Text(text, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}
