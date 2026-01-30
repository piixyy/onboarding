import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter/services.dart';
import '../core/theme/dashboard_styles.dart';
import '../models/health_data.dart';
import '../services/simple_step_counter.dart';

class HealthDetailScreen extends StatefulWidget {
  final HealthData healthData;
  final Function(int)? onAddWater;

  const HealthDetailScreen({
    Key? key,
    required this.healthData,
    this.onAddWater,
  }) : super(key: key);

  @override
  State<HealthDetailScreen> createState() => _HealthDetailScreenState();
}

class _HealthDetailScreenState extends State<HealthDetailScreen> {
  int localWaterMl = 0;
  bool isSteps = false;
  int todaySteps = 0;
  late StreamSubscription<int> _sub;

  @override
  void initState() {
    super.initState();

    if (widget.healthData.title == 'Water') {
      localWaterMl = (double.parse(widget.healthData.value) * 1000).toInt();
    }

    isSteps = widget.healthData.title == 'Steps';

    if (isSteps) {
      todaySteps = SimpleStepCounter().steps;

      _sub = SimpleStepCounter().stepStream.listen((steps) {
        setState(() {
          todaySteps = steps;
        });
      });
    }
  }

  @override
  void dispose() {
    if (isSteps) {
      _sub.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DashboardStyles.backgroundColor,
      appBar: AppBar(
        backgroundColor: DashboardStyles.backgroundColor,
        elevation: 0,
        title: Text(
          widget.healthData.title,
          style: DashboardStyles.sectionTitleTextStyle,
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: DashboardStyles.textPrimary,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: DashboardStyles.primaryBlue),
            onPressed: () {
              HapticFeedback.lightImpact();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Edit ${widget.healthData.title}')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(DashboardStyles.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Main Value Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(DashboardStyles.largePadding),
              decoration: BoxDecoration(
                color: DashboardStyles.cardColor,
                borderRadius: BorderRadius.circular(
                  DashboardStyles.cardBorderRadius,
                ),
                boxShadow: DashboardStyles.cardShadow,
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: widget.healthData.iconColor.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      widget.healthData.icon,
                      color: widget.healthData.iconColor,
                      size: 48,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    isSteps
                        ? todaySteps.toString()
                        : widget.healthData.title == 'Water'
                        ? (localWaterMl / 1000).toStringAsFixed(1)
                        : widget.healthData.value,

                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: DashboardStyles.textPrimary,
                    ),
                  ),

                  Text(
                    widget.healthData.unit,
                    style: DashboardStyles.cardSubtitleTextStyle.copyWith(
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: DashboardStyles.defaultPadding),

            // Progress Section
            if (widget.healthData.progress != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(DashboardStyles.defaultPadding),
                decoration: BoxDecoration(
                  color: DashboardStyles.cardColor,
                  borderRadius: BorderRadius.circular(
                    DashboardStyles.cardBorderRadius,
                  ),
                  boxShadow: DashboardStyles.cardShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily Goal Progress',
                      style: DashboardStyles.sectionTitleTextStyle,
                    ),
                    const SizedBox(height: 16),
                    LinearProgressIndicator(
                      value: widget.healthData.progress ?? 0,
                      backgroundColor: DashboardStyles.backgroundColor,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        widget.healthData.iconColor,
                      ),
                      minHeight: 10,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${((widget.healthData.progress ?? 0) * 100).toInt()}% of daily goal',
                      style: DashboardStyles.cardSubtitleTextStyle,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: DashboardStyles.defaultPadding),
            ],

            if (widget.healthData.title == 'Water' &&
                widget.onAddWater != null) ...[
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                 
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        localWaterMl += 250;
                      });
                      widget.onAddWater!.call(250);
                    },
                    child: const Text('+250 ml'),
                  ),

                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        localWaterMl += 500;
                      });
                      widget.onAddWater!.call(500);
                    },
                    child: const Text('+500 ml'),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 15),

            // Weekly Stats
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(DashboardStyles.defaultPadding),
              decoration: BoxDecoration(
                color: DashboardStyles.cardColor,
                borderRadius: BorderRadius.circular(
                  DashboardStyles.cardBorderRadius,
                ),
                boxShadow: DashboardStyles.cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'This Week',
                    style: DashboardStyles.sectionTitleTextStyle,
                  ),
                  const SizedBox(height: 16),
                  _buildWeekStat('Monday', '7,234'),
                  _buildWeekStat('Tuesday', '9,102'),
                  _buildWeekStat('Wednesday', '8,542'),
                  _buildWeekStat('Thursday', '6,891'),
                  _buildWeekStat('Friday', '8,234'),
                  _buildWeekStat('Saturday', '10,456'),
                  _buildWeekStat('Sunday', '5,678', isLast: true),
                ],
              ),
            ),

            const SizedBox(height: DashboardStyles.defaultPadding),

            // Tips Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(DashboardStyles.defaultPadding),
              decoration: BoxDecoration(
                color: DashboardStyles.cardColor,
                borderRadius: BorderRadius.circular(
                  DashboardStyles.cardBorderRadius,
                ),
                boxShadow: DashboardStyles.cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Health Tips',
                    style: DashboardStyles.sectionTitleTextStyle,
                  ),
                  const SizedBox(height: 16),
                  _buildTip('💧', 'Stay hydrated throughout the day'),
                  _buildTip('🏃', 'Take regular walking breaks'),
                  _buildTip('🥗', 'Maintain a balanced diet', isLast: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeekStat(String day, String value, {bool isLast = false}) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(day, style: DashboardStyles.cardSubtitleTextStyle),
            Text(value, style: DashboardStyles.cardTitleTextStyle),
          ],
        ),
        if (!isLast) ...[
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildTip(String emoji, String text, {bool isLast = false}) {
    return Column(
      children: [
        Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(text, style: DashboardStyles.cardSubtitleTextStyle),
            ),
          ],
        ),
        if (!isLast) const SizedBox(height: 12),
      ],
    );
  }
}
