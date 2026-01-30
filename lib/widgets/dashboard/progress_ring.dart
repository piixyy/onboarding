import 'package:flutter/material.dart';
import 'package:onboarding/core/theme/dashboard_styles.dart';

class ProgressRing extends StatefulWidget {
  final String title;
  final String value;
  final String unit;
  final double progress;
  final Color color;
  final VoidCallback onTap;
  
  const ProgressRing({
    Key? key,
    required this.title,
    required this.value,
    required this.unit,
    required this.progress,
    required this.color,
    required this.onTap,
  }) : super(key: key);

  @override
  State<ProgressRing> createState() => _ProgressRingState();
}

class _ProgressRingState extends State<ProgressRing> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _animation = Tween<double>(begin: 0.0, end: widget.progress).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOut,
      ),
    );
    
    _controller.forward();
  }
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Column(
        children: [
          SizedBox(
            width: 80,
            height: 80,
            child: AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return Stack(
                  children: [
                    SizedBox(
                      width: 80,
                      height: 80,
                      child: CircularProgressIndicator(
                        value: _animation.value,
                        strokeWidth: 8,
                        backgroundColor: DashboardStyles.backgroundColor,
                        valueColor: AlwaysStoppedAnimation<Color>(widget.color),
                      ),
                    ),
                    Center(
                      child: Text(
                        '${(_animation.value * 100).toInt()}%',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: DashboardStyles.textPrimary,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.title,
            style: DashboardStyles.cardSubtitleTextStyle,
          ),
          Text(
            '${widget.value} ${widget.unit}',
            style: DashboardStyles.cardTitleTextStyle,
          ),
        ],
      ),
    );
  }
}