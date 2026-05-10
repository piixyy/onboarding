import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // If using Firebase
import 'package:firebase_auth/firebase_auth.dart';
import '../core/theme/dashboard_styles.dart';
import 'package:intl/intl.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: DashboardStyles.backgroundColor,
      appBar: AppBar(
        backgroundColor: DashboardStyles.backgroundColor,
        elevation: 0,
        title: const Text('Notifications', style: DashboardStyles.sectionTitleTextStyle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: DashboardStyles.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      // Using StreamBuilder to listen to notification logs in real-time
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .collection('notification_logs')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('No notifications yet', style: DashboardStyles.cardSubtitleTextStyle),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.docs.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              var data = snapshot.data!.docs[index].data() as Map<String, dynamic>;
              DateTime date = (data['timestamp'] as Timestamp).toDate();

              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _getIconColor(data['type']),
                    child: Icon(_getIcon(data['type']), color: Colors.white, size: 20),
                  ),
                  title: Text(data['title'] ?? 'Notification', 
                    style: DashboardStyles.cardTitleTextStyle.copyWith(fontSize: 16)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(data['body'] ?? '', style: DashboardStyles.cardSubtitleTextStyle),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('MMM d, h:mm a').format(date),
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }

  // Helper to change icon based on notification type (Water, Medicine, Steps)
// Helper to change icon based on notification type
  IconData _getIcon(String? type) {
    switch (type) {
      case 'water': 
        return Icons.water_drop;
      case 'medicine': 
        return Icons.medication;
      case 'steps': 
        return Icons.directions_walk;
      default: 
        return Icons.notifications; // This covers the 'null' return issue
    }
  }

  // Helper to change color based on notification type
  Color _getIconColor(String? type) {
    switch (type) {
      case 'water': 
        return Colors.blue;
      case 'medicine': 
        return Colors.redAccent;
      case 'steps': 
        return Colors.green;
      default: 
        return Colors.orange; // This covers the 'null' return issue
    }
  }
}