import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/medicine_model.dart';

class MedicineService {
  final _firestore = FirebaseFirestore.instance;

  Future<void> addMedicine(Medicine medicine) async {
    print('🔥 ADDING MEDICINE FOR USER ${medicine.userId}');
    await _firestore
        .collection('medicines')
        .add(medicine.toMap());  // ✅ Now works!
    print('✅ FIRESTORE ADD COMPLETE');
  }

  Stream<List<Medicine>> watchMedicines(String userId) {
    print('📡 Listening medicines for UID: $userId');
    return _firestore
        .collection('medicines')
        .where('userId', isEqualTo: userId)
        .orderBy('hour')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Medicine.fromMap(doc.id, doc.data()))  // ✅ Fixed order
            .toList());
  }

  Future<void> deleteMedicine(String docId) async {
    await _firestore.collection('medicines').doc(docId).delete();
  }
}
