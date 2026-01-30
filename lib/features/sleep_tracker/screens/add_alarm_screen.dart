import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../app_navigation.dart';
import '../widgets/app_bar.dart';
import '../widgets/settings_card.dart';
import '../widgets/toggle_card.dart';

class AddAlarmScreen extends StatefulWidget {
  const AddAlarmScreen({super.key});

  @override
  State<AddAlarmScreen> createState() => _AddAlarmScreenState();
}

class _AddAlarmScreenState extends State<AddAlarmScreen> {
  bool vibrateEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: CustomAppBar(
        title: 'Add Alarm',
        onBackPressed: () => Navigator.pop(context),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  SettingsCard(
                    icon: Icons.bedtime,
                    title: 'Bedtime',
                    value: '09:00 pm',
                    onTap: () {},
                  ),
                  const SizedBox(height: 16),
                  SettingsCard(
                    icon: Icons.access_time,
                    title: 'Hours of Sleep',
                    value: '8 hours 30 minutes',
                    onTap: () {},
                  ),
                  const SizedBox(height: 16),
                  SettingsCard(
                    icon: Icons.calendar_today,
                    title: 'Repeat',
                    value: 'Mon to Fri',
                    onTap: () {},
                  ),
                  const SizedBox(height: 16),
                  ToggleCard(
                    icon: Icons.vibration,
                    title: 'Vibrate When Alarm Sound',
                    isToggled: vibrateEnabled,
                    onToggle: (value) {
                      setState(() {
                        vibrateEnabled = value;
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () => AppNavigation.goBack(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: EdgeInsets.zero,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primaryPurple, AppColors.primaryPink],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Text(
                      'Add',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}