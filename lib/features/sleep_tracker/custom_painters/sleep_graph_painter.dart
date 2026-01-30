import 'package:flutter/material.dart';
import '../app_colors.dart';

class SleepGraphPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [AppColors.primaryBlue, AppColors.primaryPurple],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final path = Path();
    
    // Create a smooth curve for the graph
    final points = [
      Offset(0, size.height * 0.7),
      Offset(size.width * 0.14, size.height * 0.6),
      Offset(size.width * 0.28, size.height * 0.5),
      Offset(size.width * 0.42, size.height * 0.4),
      Offset(size.width * 0.57, size.height * 0.2), // Thursday peak
      Offset(size.width * 0.71, size.height * 0.45),
      Offset(size.width * 0.85, size.height * 0.55),
      Offset(size.width, size.height * 0.65),
    ];

    path.moveTo(points[0].dx, points[0].dy);
    
    for (int i = 0; i < points.length - 1; i++) {
      final cp1x = points[i].dx + (points[i + 1].dx - points[i].dx) / 3;
      final cp1y = points[i].dy;
      final cp2x = points[i].dx + 2 * (points[i + 1].dx - points[i].dx) / 3;
      final cp2y = points[i + 1].dy;
      
      path.cubicTo(cp1x, cp1y, cp2x, cp2y, points[i + 1].dx, points[i + 1].dy);
    }
    
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}