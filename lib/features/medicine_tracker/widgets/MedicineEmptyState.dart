import 'package:flutter/material.dart';
import '../animations/fade_animation.dart';

class MedicineEmptyState extends StatelessWidget {
  const MedicineEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return FadeAnimation(
      .5,
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Image.asset(
            'assets/images/emergency.png',
            height: 120,
            width: 120,
            fit: BoxFit.cover,
          ),
          const SizedBox(height: 8),
          const Text(
            'No Medicine Added yet',
            style: TextStyle(
              fontWeight: FontWeight.w300,
              fontSize: 16,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
