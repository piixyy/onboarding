import 'package:flutter/material.dart';
import '../animations/fade_animation.dart'; // Ensure this file exists

class MedicineEmptyState extends StatelessWidget {
  const MedicineEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return FadeAnimation(
      .5,
      // Wrap the Column in a Center widget to center it horizontally on the screen
      Center( 
        child: Column(
          // mainAxisAlignment centers children vertically *within* the Column
          mainAxisAlignment: MainAxisAlignment.center, 
          // crossAxisAlignment centers children horizontally *within* the Column
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Image.asset(
              'assets/images/emergency.png',
              height: 120,
              width: 120,
              fit: BoxFit.cover,
            ),
            const SizedBox(height: 16), // Slightly increased spacing
            const Text(
              'No Medicine Added yet',
              textAlign: TextAlign.center, // Center the text itself
              style: TextStyle(
                fontWeight: FontWeight.w400, // Increased weight slightly for visibility
                fontSize: 16,
                letterSpacing: 1.0, // Reduced spacing slightly for readability
                color: Colors.grey, // Optional: add color to make it look empty
              ),
            ),
          ],
        ),
      ),
    );
  }
}