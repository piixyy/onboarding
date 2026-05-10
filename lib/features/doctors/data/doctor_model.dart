import 'package:cloud_firestore/cloud_firestore.dart';

class DoctorModel {
  final String id;
  final String name;
  final String specialty;
  final String imageUrl;
  final String address;
  final String about;
  final List<String> availableSlots;

  DoctorModel({
    required this.id,
    required this.name,
    required this.specialty,
    required this.imageUrl,
    required this.address,
    required this.about,
    required this.availableSlots,
  });

  // Helper
  bool get hasSlots => availableSlots.isNotEmpty;

  // ✅ FOR API (MockAPI / REST)
  factory DoctorModel.fromJson(Map<String, dynamic> json) {
    return DoctorModel(
      id: json['id']?.toString() 
        ?? json['_id']?.toString() 
        ?? DateTime.now().millisecondsSinceEpoch.toString(), // ✅ fallback
      name: json['name'] ?? "Unknown Doctor",
      specialty: json['specialty'] ?? "General Physician",
      imageUrl: json['imageUrl'] ?? "",
      address: json['address'] ?? "No address provided",
      about: json['about'] ?? "",
      availableSlots: (json['availableSlots'] as List?)?.isNotEmpty == true
          ? (json['availableSlots'] as List)
              .map((item) => item.toString())
              .toList()
          : [
              "09:00 AM",
              "10:00 AM",
              "11:00 AM",
              "02:00 PM",
              "03:00 PM",
              "04:00 PM"
            ],
    );
  }

  // ✅ FOR FIRESTORE
  factory DoctorModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return DoctorModel(
      id: doc.id, // 🔥 important fix
      name: data['name'] ?? "Unknown Doctor",
      specialty: data['specialty'] ?? "General Physician",
      imageUrl: data['imageUrl'] ?? "",
      address: data['address'] ?? "No address provided",
      about: data['about'] ?? "",
      availableSlots: (data['availableSlots'] as List?)?.isNotEmpty == true
          ? (data['availableSlots'] as List)
              .map((item) => item.toString())
              .toList()
          : [
              "09:00 AM",
              "10:00 AM",
              "11:00 AM",
              "02:00 PM",
              "03:00 PM",
              "04:00 PM"
            ],
    );
  }

  // ✅ Convert to JSON (for saving)
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'specialty': specialty,
      'imageUrl': imageUrl,
      'address': address,
      'about': about,
      'availableSlots': availableSlots,
    };
  }
}