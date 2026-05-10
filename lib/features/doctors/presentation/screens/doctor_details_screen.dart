import 'package:flutter/material.dart';
import '../../data/doctor_model.dart';
// FIX 1: Ensure this path is correct. If the file is in 'screens', 
// and the widget is in 'widgets', the path should be correct. 
// If you get an error here, check your actual folder structure.
import '../widgets/booking_section.dart'; 

class DoctorDetailsScreen extends StatelessWidget {
  final DoctorModel doctor;

  const DoctorDetailsScreen({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(doctor.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Doctor Profile Header
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: doctor.imageUrl.isNotEmpty 
                    ? Image.network(doctor.imageUrl, width: 100, height: 100, fit: BoxFit.cover)
                    : Container(width: 100, height: 100, color: Colors.grey[300], child: const Icon(Icons.person)),
                ),
                const SizedBox(width: 16),
                // Wrap in Expanded to prevent overflow errors if names are long
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(doctor.name, style: Theme.of(context).textTheme.headlineSmall),
                      Text(doctor.specialty, style: const TextStyle(color: Colors.grey)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.location_on, size: 16, color: Colors.blue),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(doctor.address, style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // 2. Action Buttons (Call, Website, etc.)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildActionButton(Icons.call, "Call", Colors.blue),
                _buildActionButton(Icons.language, "Website", Colors.orange),
                _buildActionButton(Icons.message, "Chat", Colors.green),
              ],
            ),

            const SizedBox(height: 24),

            // 3. About Section
            const Text("About", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(doctor.about, style: const TextStyle(color: Colors.black87, height: 1.5)),

            const SizedBox(height: 24),

            // 4. Booking Section (Interactive)
            const Text("Book Appointment", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            
            // FIX 2: Ensure the class name inside booking_section.dart 
            // is exactly 'BookingSection'.
            BookingSection(doctor: doctor),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, Color color) {
    return Column(
      children: [
        // FIX 3: Replaced withOpacity(0.1) with withValues(alpha: 0.1)
        CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.1), 
          child: Icon(icon, color: color)
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}