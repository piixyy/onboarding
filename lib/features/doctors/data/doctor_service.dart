import 'package:cloud_firestore/cloud_firestore.dart';

class DoctorService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 1. Book an appointment (STILL NEEDS FIREBASE)
  Future<void> bookAppointment({
    required String doctorId,
    required String userId,
    required DateTime date,
    required String timeSlot,
    required String doctorName,      // ✅ ADD
    required String doctorImage,
    String? note,
  }) async {
    await _db.collection('appointments').add({
  'doctorId': doctorId,
  'doctorName': doctorName,     // ✅ ADD
  'doctorImage': doctorImage,   // ✅ ADD
  'userId': userId,
  'appointmentDate': Timestamp.fromDate(date),
  'timeSlot': timeSlot,
  'status': 'upcoming',
  'createdAt': FieldValue.serverTimestamp(),
});
  }

  // 2. Fetch User Appointments (STILL NEEDS FIREBASE)
  Stream<QuerySnapshot> getUserAppointments(String userId) {
    return _db
        .collection('appointments')
        .where('userId', isEqualTo: userId)
        .orderBy('appointmentDate', descending: true)
        .snapshots();
  }
}