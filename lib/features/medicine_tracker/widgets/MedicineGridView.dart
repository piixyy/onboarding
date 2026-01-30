import 'package:flutter/material.dart';
import '../models/medicine_model.dart';
import 'medicine_card.dart';

class MedicineGridView extends StatelessWidget {
  final List<Medicine> medicines;

  const MedicineGridView({super.key, required this.medicines});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.85,
      ),
      itemCount: medicines.length,
      itemBuilder: (context, index) {
        return MedicineCard(medicine: medicines[index]);
      },
    );
  }
}
