import 'data.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter/material.dart';

class RenderItem extends StatelessWidget {
  final OnboardingData item;
  final int index;
  final double page;

  const RenderItem({
    super.key,
    required this.item,
    required this.index,
    required this.page,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final double scale = (1 - (page - index).abs()).clamp(0.85, 1.0);

    return Transform.scale(
      scale: scale,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center, // 👈 IMPORTANT
        children: [
          // 🔥 LOTTIE (RESPONSIVE & BIG)
          Lottie.asset(
            item.image,
            width: size.width * 0.85,     // 👈 controls size
            height: size.height * 0.4,    // 👈 responsive
            fit: BoxFit.contain,
            repeat: true,
          ),

          const SizedBox(height: 30),

          // TITLE
          Text(
            item.title,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 16),

          // SUBTITLE
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Text(
              item.subtitle,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
