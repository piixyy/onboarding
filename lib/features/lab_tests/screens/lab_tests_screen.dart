import 'package:flutter/material.dart';

class LabTestsScreen extends StatelessWidget {
  const LabTestsScreen({Key? key}) : super(key: key);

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
                    const Spacer(),
                    const Icon(Icons.search, color: Colors.white),
                    const SizedBox(width: 12),
                    const Icon(Icons.notifications_none, color: Colors.white),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                "All Tests",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              // 🔹 Test Cards
              Expanded(
                child: ListView(
                  children: const [
                    _LabTestCard(
                      title: "Blood Test",
                      imagePath: "assets/images/bloodtest.jpg",
                    ),
                    SizedBox(height: 16),
                    _LabTestCard(
                      title: "Diabites Test",
                      imagePath: "assets/images/diebites.jpg",
                    ),
                     _LabTestCard(
                      title: "Thyroid Test",
                      imagePath: "assets/images/thyroid.jpg",
                    ),
                     _LabTestCard(
                      title: "Liver Test",
                      imagePath: "assets/images/liverfunction.jpg",
                    ),
                     _LabTestCard(
                      title: "Kidney Test",
                      imagePath: "assets/images/kidney.jpg",
                    ),
                     _LabTestCard(
                      title: "Pregnancy Test",
                      imagePath: "assets/images/pregnancy.jpg",
                    ),
                     _LabTestCard(
                      title: "Full body Test",
                      imagePath: "assets/images/fullbody.jpg",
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
  final String title;
  final String imagePath;

  const _LabTestCard({
    required this.title,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
  padding: const EdgeInsets.all(18),
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(22),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.05),
        blurRadius: 14,
        offset: const Offset(0, 8),
      ),
    ],
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AspectRatio(
        aspectRatio: 16 / 9,
        child: Image.asset(
          imagePath,
          fit: BoxFit.contain,
        ),
      ),

      const SizedBox(height: 16),

      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Text(
            "Free",
            style: TextStyle(
              color: Color(0xff1E88E5),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),

      const SizedBox(height: 12),

      Row(
        children: const [
          _InfoItem(icon: Icons.calendar_today, text: "21 Oct, 1:00 pm"),
          SizedBox(width: 18),
          _InfoItem(icon: Icons.timer, text: "3 min"),
        ],
      ),

      const SizedBox(height: 10),

      Row(
        children: const [
          _InfoItem(icon: Icons.people, text: "242 enrolled"),
          SizedBox(width: 18),
          _InfoItem(icon: Icons.help_outline, text: "25 Questions"),
        ],
      ),
    ],
  ),
);

  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoItem({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey),
        const SizedBox(width: 5),
        Text(
          text,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}
