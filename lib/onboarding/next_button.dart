import 'package:flutter/material.dart';

class NextButton extends StatelessWidget {
  final PageController controller;
  final double page;
  final int length;
  final VoidCallback onFinish;

  const NextButton({
    super.key,
    required this.controller,
    required this.page,
    required this.length,
    required this.onFinish,
  });

  @override
  Widget build(BuildContext context) {
    bool isLast = page.round() == length - 1;

    return GestureDetector(
      onTap: () {
        if (isLast) {
          // If last page → Go to login screen
          onFinish();
        } else {
          // Move to next onboarding page
          controller.nextPage(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      },
      child: Container(
        height: 60,
        width: 60,
        decoration: const BoxDecoration(
          color: Colors.black,
          shape: BoxShape.circle,
        ),
        child: Icon(
          isLast ? Icons.check : Icons.arrow_forward,
          color: Colors.white,
          size: 28,
        ),
      ),
    );
  }
}
