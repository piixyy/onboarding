import 'package:flutter/material.dart';
import 'models/medicine_model.dart';
import 'services/medicine_service.dart';
import 'widgets/medicine_grid_view.dart';
import 'widgets/medicine_empty_state.dart';
import 'widgets/add_medicine.dart';
import 'notifications/notification_manager.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MedicineTrackerScreen extends StatelessWidget {
  final MedicineService _service = MedicineService(); // ✅ Fixed field

   MedicineTrackerScreen({super.key}); // ✅ Added const

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    // 🔐 SAFETY CHECK
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('User not logged in')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Medication Reminder')),
      body: StreamBuilder<List<Medicine>>(
        stream: _service.watchMedicines(user.uid),
        builder: (context, snapshot) {
          // 🔴 ERROR STATE
          if (snapshot.hasError) {
            print('🔥 Firestore error: ${snapshot.error}');
            return const Center(
              child: Text(
                'Something went wrong 😥',
                style: TextStyle(color: Colors.red),
              ),
            );
          }

          // ⏳ LOADING STATE
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // 📭 EMPTY STATE
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const MedicineEmptyState();
          }

          // ✅ SUCCESS
          final medicines = snapshot.data!;
          return MedicineGridView(medicines: medicines);
        },
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: FloatingActionButton(
          onPressed: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              builder: (_) => AddMedicine(
                MediaQuery.of(context).size.height,
                _service,
                NotificationManager(), // ✅ Singleton - perfect!
              ),
            );
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
