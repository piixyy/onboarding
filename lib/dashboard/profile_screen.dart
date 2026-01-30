import 'package:flutter/material.dart';
import '../core/theme/dashboard_styles.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Logout'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              Navigator.pop(context); // close dialog
              await _logout(context);
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    // ❗ DO NOT navigate manually to Login
    // AuthGate / StartupGate will handle it automatically
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [const Color(0xFFF8F9FB), const Color(0xFFF0F4F8)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Profile', style: DashboardStyles.greetingStyle),
                const SizedBox(height: 24),
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: const Color(0xFF4A90E2).withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.person,
                          color: Color(0xFF4A90E2),
                          size: 60,
                        ),
                      ),

                      Text(
                        user?.displayName ?? 'User',
                        style: DashboardStyles.sectionTitleStyle,
                      ),

                      Text(
                        user?.email ?? '',
                        style: DashboardStyles.subtitleStyle,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                Expanded(
                  child: ListView(
                    children: [
                      _buildProfileOption(
                        'Personal Information',
                        Icons.person,
                        const Color(0xFF4A90E2),
                        () {
                          // Navigate to personal information
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildProfileOption(
                        'Health Goals',
                        Icons.flag,
                        const Color(0xFF76D7C4),
                        () {
                          // Navigate to health goals
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildProfileOption(
                        'Notifications',
                        Icons.notifications,
                        const Color(0xFFA29EF3),
                        () {
                          // Navigate to notifications
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildProfileOption(
                        'Privacy & Security',
                        Icons.lock,
                        const Color(0xFFFF8FA2),
                        () {
                          // Navigate to privacy & security
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildProfileOption(
                        'Help & Support',
                        Icons.help,
                        const Color(0xFF4A90E2),
                        () {
                          // Navigate to help & support
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildProfileOption(
                        'About',
                        Icons.info,
                        const Color(0xFF76D7C4),
                        () {
                          // Navigate to about
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildProfileOption(
                        'Logout',
                        Icons.logout,
                        Colors.redAccent,
                        () => _showLogoutDialog(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileOption(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2D3436),
                ),
              ),
            ),
            if (title != 'Logout')
              Icon(
                Icons.arrow_forward_ios,
                color: Colors.grey.shade400,
                size: 16,
              ),
          ],
        ),
      ),
    );
  }
}
