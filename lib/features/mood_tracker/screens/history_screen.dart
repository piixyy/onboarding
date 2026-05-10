import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/storage_service.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text("Mood History", 
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: StorageService().getEntries(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.deepPurple));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history_edu_rounded, size: 60, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text("No logs yet. Start tracking!", 
                    style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                ],
              ),
            );
          }

          final logs = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            itemCount: logs.length,
            itemBuilder: (context, index) {
              final log = logs[index];
              final DateTime date = DateTime.parse(log['date']);
              
              final List<dynamic> activities = log['activities'] ?? [];

              return Container(
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04), // Fixed withValues
                      blurRadius: 15, 
                      offset: const Offset(0, 6)
                    )
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                DateFormat('EEEE').format(date),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              Text(
                                DateFormat('MMM d, yyyy').format(date),
                                style: TextStyle(color: Colors.grey[500], fontSize: 13),
                              ),
                            ],
                          ),
                          Text(
                            _getMoodEmoji(log['mood']), 
                            style: const TextStyle(fontSize: 32)
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 15),
                        child: Divider(color: Color(0xFFEEEEEE), height: 1),
                      ),
                      
                      const Text("My Thoughts", 
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                      const SizedBox(height: 6),
                      Text(
                        log['thoughts'] ?? "No thoughts recorded.",
                        style: const TextStyle(fontSize: 15, color: Colors.black87, height: 1.4),
                      ),
                      
                      const SizedBox(height: 20),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.deepPurple.withValues(alpha: 0.04), // Fixed withValues
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Colors.deepPurple.withValues(alpha: 0.08)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: const [
                                Icon(Icons.auto_awesome_rounded, size: 16, color: Colors.deepPurple),
                                SizedBox(width: 8),
                                Text("AI INSIGHT", 
                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.deepPurple)), // Fixed FontWeight.w900
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              log['insight'] ?? "Take a deep breath and stay present.",
                              style: const TextStyle(fontSize: 14, fontStyle: FontStyle.italic, color: Colors.black87), // Fixed color name
                            ),
                            const SizedBox(height: 16),
                            const Text("Suggested Activities:", 
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black54)),
                            const SizedBox(height: 10),
                            
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: activities.map((activity) => Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(color: Colors.deepPurple.withValues(alpha: 0.1)),
                                ),
                                child: Text(
                                  "✨ $activity",
                                  style: const TextStyle(fontSize: 12, color: Colors.deepPurple, fontWeight: FontWeight.w500),
                                ),
                              )).toList(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _getMoodEmoji(String? mood) {
    switch (mood) {
      case 'Rad': return '🤩';
      case 'Good': return '🙂';
      case 'Meh': return '😐';
      case 'Bad': return '😔';
      case 'Awful': return '😫';
      default: return '😶';
    }
  }
}