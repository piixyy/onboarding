class Medicine {
  final String id;
  final String name;
  final String dose;
  final String image;
  final int hour;
  final int minute;
  final String userId;
  final int notificationId;

  Medicine({
    required this.id,
    required this.name,
    required this.dose,
    required this.image,
    required this.hour,
    required this.minute,
    required this.userId,
    required this.notificationId,
  });

  // 🔥 FIX #1: Add toMap() method
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'dose': dose,
      'image': image,
      'hour': hour,
      'minute': minute,
      'userId': userId,
      'notificationId': notificationId,
    };
  }

  // 🔥 FIX #2: Fix fromMap() - correct parameter order
  factory Medicine.fromMap(String docId, Map<String, dynamic> data) {
    return Medicine(
      id: docId,
      name: data['name'] ?? '',
      dose: data['dose'] ?? '',
      image: data['image'] ?? '',
      hour: data['hour'] ?? 0,
      minute: data['minute'] ?? 0,
      userId: data['userId'] ?? '',
      notificationId: data['notificationId'] ?? 0,
    );
  }
}
