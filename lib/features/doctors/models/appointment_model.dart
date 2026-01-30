class AppointmentModel {
  final String doctorName;
  final String patientName;
  final String date;
  final String time;
  final String type; // 'video' or 'clinic'
  final double price;

  AppointmentModel({
    required this.doctorName,
    required this.patientName,
    required this.date,
    required this.time,
    required this.type,
    required this.price,
  });
}
