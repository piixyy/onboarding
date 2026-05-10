import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../data/doctor_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class MyAppointmentsScreen extends StatefulWidget {
  const MyAppointmentsScreen({super.key});

  @override
  State<MyAppointmentsScreen> createState() => _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState extends State<MyAppointmentsScreen> {
  final DoctorService _service = DoctorService();

  // FIX: Added doctorId as a parameter here so it can be passed to the delete function
  void _confirmCancellation(
    BuildContext context,
    String appointmentId,
    String doctorId,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: const Text("Cancel Appointment?"),
          content: const Text(
            "Are you sure you want to cancel this booking? This action cannot be undone.",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("No, Keep it"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () async {
                Navigator.pop(context); // Close dialog
                // FIX: Now passing both required arguments
                await _deleteAppointment(appointmentId, doctorId);
              },
              child: const Text(
                "Yes, Cancel",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteAppointment(String appointmentId, String doctorId) async {
    try {
      // 1. Delete the record from Firestore
      await FirebaseFirestore.instance
          .collection('appointments')
          .doc(appointmentId)
          .delete();

      // 2. Cancel the specific local notification
      // FIX: Using the named parameter 'id' to solve the "Too many positional arguments" error
      await FlutterLocalNotificationsPlugin().cancel(id: doctorId.hashCode);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Appointment & Reminder Cancelled"),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F5),
      appBar: AppBar(
        title: const Text(
          "My Bookings",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: user == null
          ? const Center(child: Text("Please login to see appointments"))
          : StreamBuilder<QuerySnapshot>(
              stream: _service.getUserAppointments(user.uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 80,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "No appointments yet",
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: snapshot.data!.docs.length,

                  itemBuilder: (context, index) {
                    var appointmentDoc = snapshot.data!.docs[index];
                    var data = appointmentDoc.data() as Map<String, dynamic>;
                    DateTime date = (data['appointmentDate'] as Timestamp)
                        .toDate();
                    String doctorId = data['doctorId'] ?? "";
                    print(
                      "DEBUG: Looking for Doctor Document with ID: '$doctorId'",
                    );

                    if (doctorId.isEmpty) {
                      return const ListTile(title: Text("Invalid doctor data"));
                    }

                    return FutureBuilder<DocumentSnapshot>(
                      future: FirebaseFirestore.instance
                          .collection('doctors')
                          .doc(doctorId)
                          .get(),
                      builder: (context, doctorSnapshot) {
                        // 1. Handle Loading
                        if (doctorSnapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(child: LinearProgressIndicator());
                        }

                        // 2. Check if the document actually exists in Firestore
                        if (!doctorSnapshot.hasData ||
                            !doctorSnapshot.data!.exists) {
                          return const ListTile(
                            title: Text("Doctor not found"),
                            subtitle: Text(
                              "Check if the ID is correct in Firestore",
                            ),
                          );
                        }

                        // 3. Data exists, now parse it
                        var doctorData =
                            doctorSnapshot.data!.data() as Map<String, dynamic>;
                        String doctorName =
                            doctorData['name'] ?? "Name Missing in DB";
                        String doctorImage = doctorData['imageUrl'] ?? "";
                        return Card(
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                            side: BorderSide(color: Colors.grey.shade200),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(12),
                            leading: CircleAvatar(
                              radius: 28,
                              backgroundImage: doctorImage.isNotEmpty
                                  ? NetworkImage(doctorImage)
                                  : null,
                              child: doctorImage.isEmpty
                                  ? const Icon(Icons.person)
                                  : null,
                            ),
                            title: Text(
                              doctorName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(
                                  "${DateFormat('MMM d, yyyy').format(date)} at ${data['timeSlot']}",
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    // FIX: Changed withOpacity to withValues
                                    color: Colors.green.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: const Text(
                                    "CONFIRMED",
                                    style: TextStyle(
                                      color: Colors.green,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.redAccent,
                              ),
                              // FIX: Passing doctorId here so the dialog knows which notification to cancel
                              onPressed: () => _confirmCancellation(
                                context,
                                appointmentDoc.id,
                                doctorId,
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
    );
  }
}
