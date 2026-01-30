import 'package:flutter/material.dart';
import 'package:onboarding/core/theme/dashboard_styles.dart';
import 'package:onboarding/models/health_data.dart';

class TodayActivityCard extends StatefulWidget {
  final Activity activity;
  final VoidCallback onTap;
  
  const TodayActivityCard({
    Key? key,
    required this.activity,
    required this.onTap,
  }) : super(key: key);

  @override
  State<TodayActivityCard> createState() => _TodayActivityCardState();
}

class _TodayActivityCardState extends State<TodayActivityCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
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
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.scale(
          scale: _animation.value,
          child: GestureDetector(
            onTap: widget.onTap,
            child: Container(
              margin: const EdgeInsets.only(bottom: DashboardStyles.smallPadding),
              padding: const EdgeInsets.all(DashboardStyles.defaultPadding),
              decoration: BoxDecoration(
                color: DashboardStyles.cardColor,
                borderRadius: BorderRadius.circular(DashboardStyles.cardBorderRadius),
                boxShadow: DashboardStyles.cardShadow,
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: widget.activity.iconColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      widget.activity.icon,
                      color: widget.activity.iconColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: DashboardStyles.defaultPadding),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.activity.name,
                          style: DashboardStyles.cardTitleTextStyle,
                        ),
                        Text(
                          widget.activity.time,
                          style: DashboardStyles.cardSubtitleTextStyle,
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: DashboardStyles.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}