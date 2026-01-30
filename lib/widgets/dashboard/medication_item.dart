import 'package:flutter/material.dart';
import 'package:onboarding/core/theme/dashboard_styles.dart';
import 'package:onboarding/models/health_data.dart';

class MedicationItem extends StatefulWidget {
  final Medication medication;
  final VoidCallback onTap;
  
  const MedicationItem({
    Key? key,
    required this.medication,
    required this.onTap,
  }) : super(key: key);

  @override
  State<MedicationItem> createState() => _MedicationItemState();
}

class _MedicationItemState extends State<MedicationItem> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _animation;
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _animation = Tween<Offset>(
      begin: const Offset(-1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));
    
    _controller.forward();
  }
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _animation,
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
                  color: DashboardStyles.primaryPurple.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.medication,
                  color: DashboardStyles.primaryPurple,
                  size: 24,
                ),
              ),
              const SizedBox(width: DashboardStyles.defaultPadding),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.medication.name,
                      style: DashboardStyles.cardTitleTextStyle,
                    ),
                    Text(
                      widget.medication.dosage,
                      style: DashboardStyles.cardSubtitleTextStyle,
                    ),
                  ],
                ),
              ),
              Text(
                widget.medication.time,
                style: DashboardStyles.cardTitleTextStyle,
              ),
              const SizedBox(width: 8),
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
  }
}